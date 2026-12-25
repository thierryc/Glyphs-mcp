"""In-memory response metrics for kerning proof runs on this sidecar."""

from collections import OrderedDict
from hashlib import sha256
import logging
from time import time
from uuid import uuid4

from fastmcp.server.middleware import Middleware
from mcp.types import CallToolResult, TextContent

# read_entities emits the same compact JSON twice, once escaped as a text
# block and once as structuredContent. Exclude JSON-RPC and transport framing.
_EMPTY = CallToolResult(content=[TextContent(type='text', text='')], structuredContent={})
_RESULT_OVERHEAD = len(_EMPTY.model_dump_json(by_alias=True, exclude_none=True).encode()) - len(b'{}')


class ProofUsage(Middleware):
    def __init__(self):
        self._runs = OrderedDict()
        self._continuations = OrderedDict()

    def snapshot(self):
        return [dict(run) for run in reversed(self._runs.values())]

    async def on_call_tool(self, context, call_next):
        result = await call_next(context)
        if context.message.name != 'read_entities':
            return result
        selectors = (context.message.arguments or {}).get('entities')
        if not isinstance(selectors, list) or len(selectors) != 1:
            return result
        selector = selectors[0]
        if not isinstance(selector, dict) or selector.get('kind') != 'kerning_proof':
            return result
        try:
            payload = result.structured_content
            if not isinstance(payload, dict) or len(result.content) != 1 or result.content[0].type != 'text':
                return result
            next_cursor = payload['data'][0]['values']['nextCursor'] if payload.get('ok') is True else None
            raw = result.content[0].text.encode('utf-8')
            response_bytes = _RESULT_OVERHEAD + 2 * len(raw) + raw.count(b'"') + raw.count(b'\\')
            self._record(selector, next_cursor, response_bytes, (len(raw) + 3) // 4)
        except Exception:
            # Telemetry must never replace a successful read or its original error.
            logging.getLogger(__name__).debug('Skipped proof usage sample', exc_info=True)
        return result

    def _record(self, selector, next_cursor, response_bytes, estimated_tokens):
        mode = 'compact' if selector.get('detail') == 'compact' else 'full'

        def cursor_key(raw):
            return (mode, sha256(raw.encode('utf-8')).digest()) if isinstance(raw, str) else None

        run_id = self._continuations.get(cursor_key(selector.get('cursor')))
        if run_id not in self._runs:
            run_id = uuid4().hex
            self._runs[run_id] = dict(id=run_id, mode=mode, calls=0, responseBytes=0, estimatedTokens=0)
        run = self._runs[run_id]
        run['updatedAt'] = time()
        run['calls'] += 1
        run['responseBytes'] += response_bytes
        run['estimatedTokens'] += estimated_tokens
        self._runs.move_to_end(run_id)
        if len(self._runs) > 24:
            self._runs.popitem(last=False)

        next_key = cursor_key(next_cursor)
        if next_key is not None:
            existing = self._continuations.get(next_key, run_id)
            # Identical native scopes can yield identical cursors. Never assign
            # a continuation to an arbitrary run once that binding is ambiguous.
            self._continuations[next_key] = run_id if existing == run_id else None
            self._continuations.move_to_end(next_key)
            if len(self._continuations) > 512:
                self._continuations.popitem(last=False)
