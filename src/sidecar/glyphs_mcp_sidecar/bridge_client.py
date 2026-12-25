"""Small standard-library client for the local Glyphs bridge."""

from __future__ import annotations

from contextlib import contextmanager
from contextvars import ContextVar
import json
import time
from typing import Any
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen


_probe_deadline = ContextVar("bridge_probe_deadline", default=None)


@contextmanager
def probe_deadline(deadline):
    """Limit background reads without changing concurrent clients' socket timeouts."""
    token = _probe_deadline.set(deadline)
    try:
        yield
    finally:
        _probe_deadline.reset(token)


class BridgeClientError(RuntimeError):
    def __init__(self, code: str, message: str, details: dict[str, Any] | None = None) -> None:
        super().__init__(message)
        self.code = code
        self.message = message
        self.details = dict(details or {})


class BridgeClient:
    def __init__(self, base_url: str, token: str, *, timeout: float = 15.0) -> None:
        self.base_url = base_url.rstrip("/")
        self.token = token
        self.timeout = timeout

    def _post(self, path: str, value: dict[str, Any] | None = None) -> Any:
        request = value or {}
        save = request.get("save") if isinstance(request.get("save"), dict) else {}
        uncertain = {}
        if path in ("/v1/apply", "/v1/discard", "/v1/accept", "/v1/save", "/v1/script/run", "/v1/script/finish", "/v1/script/restore-saved", "/v1/documents/create", "/v1/documents/open", "/v1/documents/import", "/v1/documents/close", "/v1/documents/activate", "/v1/documents/edit-tab/open", "/v1/documents/duplicate"):
            patch = request.get("patch") if isinstance(request.get("patch"), dict) else {}
            uncertain["execution"] = "uncertain"
            job_id = request.get("jobId") or patch.get("jobId") or (request.get("script") or {}).get("jobId")
            save_id = request.get("saveId") or save.get("saveId")
            if job_id:
                uncertain["jobId"] = job_id
            if save_id:
                uncertain["saveId"] = save_id
            if path == "/v1/documents/create":
                uncertain["creationId"] = (request.get("creation") or {}).get("creationId")
            if path == "/v1/documents/open":
                uncertain["openId"] = (request.get("opening") or {}).get("openId")
            if path == "/v1/documents/import":
                uncertain["importId"] = (request.get("importing") or {}).get("importId")
            if path == "/v1/documents/close":
                uncertain["closeId"] = (request.get("closing") or {}).get("closeId")
            if path == "/v1/documents/activate":
                uncertain["documentId"] = request.get("documentId")
            if path == "/v1/documents/duplicate":
                uncertain["duplicationId"] = (request.get("duplication") or {}).get("duplicationId")
            if path == "/v1/documents/edit-tab/open":
                uncertain["tabOpenId"] = (request.get("tabOpening") or {}).get("tabOpenId")
        body = json.dumps(value or {}, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
        if len(body) > 4 * 1024 * 1024:
            raise BridgeClientError('request_too_large', 'bridge request exceeds 4 MiB; reduce script source or target manifest')
        request = Request(
            self.base_url + path,
            data=body,
            method="POST",
            headers={
                "Authorization": "Bearer " + self.token,
                "Content-Type": "application/json",
            },
        )
        timeout = self.timeout
        deadline = _probe_deadline.get()
        if deadline is not None and path in ("/v1/status", "/v1/operation", "/v1/save-operation"):
            timeout = min(timeout, deadline - time.monotonic())
            if timeout <= 0:
                raise BridgeClientError("bridge_timeout", "Background read budget exhausted")
        try:
            with urlopen(request, timeout=timeout) as response:
                payload = json.loads(response.read())
        except HTTPError as exc:
            try:
                payload = json.loads(exc.read())
            except Exception:
                raise BridgeClientError("bridge_http_error", str(exc), uncertain) from exc
        except (URLError, OSError, TimeoutError) as exc:
            raise BridgeClientError("bridge_unavailable", "Glyphs bridge is unavailable", uncertain) from exc
        except (ValueError, TypeError) as exc:
            raise BridgeClientError("bridge_response_invalid", "Glyphs bridge returned an invalid response", uncertain) from exc
        if not isinstance(payload, dict) or not payload.get("ok"):
            error = payload.get("error") if isinstance(payload, dict) else {}
            raise BridgeClientError(
                str((error or {}).get("code") or "bridge_failed"),
                str((error or {}).get("message") or "Glyphs bridge request failed"),
                dict((error or {}).get("details") or {}),
            )
        return payload.get("data")

    def status(self) -> dict[str, Any]:
        return self._post("/v1/status")

    def documents(self) -> list[dict[str, Any]]:
        return self._post("/v1/documents")

    def create_document(self, request: dict[str, Any]) -> dict[str, Any]:
        return self._post("/v1/documents/create", {"creation": request})

    def open_document(self, request: dict[str, Any]) -> dict[str, Any]:
        return self._post("/v1/documents/open", {"opening": request})

    def import_document(self, request: dict[str, Any]) -> dict[str, Any]:
        return self._post("/v1/documents/import", {"importing": request})

    def close_document(self, request: dict[str, Any]) -> dict[str, Any]:
        return self._post("/v1/documents/close", {"closing": request})

    def activate_document(self, document_id: str) -> dict[str, Any]:
        return self._post("/v1/documents/activate", {"documentId": document_id})

    def duplicate_document(self, request: dict[str, Any]) -> dict[str, Any]:
        return self._post("/v1/documents/duplicate", {"duplication": request})

    def open_edit_tab(self, request: dict[str, Any]) -> dict[str, Any]:
        return self._post("/v1/documents/edit-tab/open", {"tabOpening": request})

    def read_entities(self, document_id: str, entities: list[dict[str, Any]], fields: list[str]) -> list[dict[str, Any]]:
        return self._post(
            "/v1/entities",
            {"documentId": document_id, "entities": entities, "fields": fields},
        )

    def compile_features(self, request: dict[str, Any]) -> dict[str, Any]:
        return self._post("/v1/compile-features", {"compile": request})

    def apply(self, patch: dict[str, Any], *, approved_overwrites=None) -> dict[str, Any]:
        return self._post("/v1/apply", {"patch": patch, **({"approvedOverwrites": approved_overwrites} if approved_overwrites is not None else {})})

    def review_script(self, request):
        return self._post('/v1/script/review', {'script': request})

    def reviewed_script(self, job_id):
        return self._post('/v1/script/reviewed', {'jobId': job_id})

    def acknowledge_checkpoint_restore(self, identity):
        return self._post('/v1/checkpoint/finish', {'jobId': identity})

    def restore_checkpoint(self, request):
        return self._post('/v1/checkpoint/restore', {'restore': request})

    def restore_saved_script(self, request):
        return self._post('/v1/script/restore-saved', {'script': request})

    def run_script(self, request):
        return self._post('/v1/script/run', {'script': request})

    def finish_script(self, job_id):
        return self._post('/v1/script/finish', {'jobId': job_id})

    def prepare_typed(self, request):
        return self._post("/v1/edit/prepare", {"preparation": request})

    def prepared_typed(self, job_id):
        return self._post("/v1/edit/prepared", {"jobId": job_id})

    def finish_edit(self, job_id):
        return self._post('/v1/edit/finish', {'jobId': job_id})

    def operation(self, job_id: str) -> dict[str, Any]:
        return self._post("/v1/operation", {"jobId": job_id})

    def release_preview(self, job_id, document_id, bridge_session_id):
        return self._post('/v1/preview/release', dict(jobId=job_id, documentId=document_id,
                                                   bridgeSessionId=bridge_session_id))

    def discard(self, job_id: str) -> dict[str, Any]:
        return self._post("/v1/discard", {"jobId": job_id})

    def accept(self, job_id: str, save: dict[str, Any]) -> dict[str, Any]:
        return self._post("/v1/accept", {"jobId": job_id, "save": save})

    def complete_accept(
        self,
        job_id: str,
        *,
        verified: bool,
        receipt: dict[str, Any] | None = None,
        error: dict[str, Any] | None = None,
    ) -> dict[str, Any]:
        return self._post(
            "/v1/accept/complete",
            {
                "jobId": job_id,
                "verified": bool(verified),
                "receipt": receipt,
                "error": error,
            },
        )

    def save(self, request: dict[str, Any]) -> dict[str, Any]:
        return self._post("/v1/save", {"save": request})

    def save_operation(self, save_id: str) -> dict[str, Any]:
        return self._post("/v1/save-operation", {"saveId": save_id})
