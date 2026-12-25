"""M8 language proofing is bounded read-only evidence, never an edit policy."""
from copy import deepcopy
import importlib
import json
from pathlib import Path
from types import SimpleNamespace as NS
import pytest
from test_simple_v2_kerning_edits import font
from glyphs_mcp_bridge.glyphs_adapter import GlyphsAdapter
from glyphs_mcp_bridge.core import BridgeError


def api(): return importlib.import_module('glyphs_mcp_bridge.kerning_proof')


class Indexed(dict):
    def __iter__(self): return iter(self.values())
    def __getitem__(self, key):
        return list(self.values())[key] if type(key) is int else self.get(key)


def fixture(monkeypatch, rows=None):
    module = api()
    rows = rows or [('AV',['en','fr']),('VA',['en']),('AA',['fr']),('AZ',['en'])]
    monkeypatch.setattr(module.dataset, 'candidates', lambda languages: [(pair, [l for l in tags if l in languages]) for pair,tags in rows if set(tags)&set(languages)])
    f=font(); f.glyphs=Indexed(f.glyphs)
    for g in f.glyphs: g.unicode=f'{ord(g.name):04X}'
    adapter=GlyphsAdapter(NS(fonts=[f])); doc=adapter.list_documents()[0]['id']
    request=dict(kind='kerning_proof', master='M1', direction='LTR', languages=['en'], limit=1)
    return f,adapter,doc,request


def page(adapter,doc,request):
    return adapter.read_entities(doc,[request],['pairs'])[0]['values']


def pages(adapter,doc,request):
    seen=[]
    for _ in range(20):
        result=page(adapter,doc,request); seen.append(result)
        assert result['scannedGlyphs'] <= 256 and result['scannedCandidates'] <= 256
        assert len(result['items']) <= request['limit'] and len(result['skippedExamples']) <= 10
        if result['complete']: return seen
        request={**request,'cursor':result['nextCursor']}
    raise AssertionError('proof pagination did not finish')


def test_language_pages_include_covered_pairs_and_zero_exceptions_without_mutation(monkeypatch):
    f,a,d,r=fixture(monkeypatch); f.store['M1',0,'A','V']=0
    before=deepcopy(f.store)
    values=pages(a,d,r); items=[item for p in values for item in p['items']]
    assert [i['characters'] for i in items]==['AV','VA']
    first=items[0]
    assert first['proof']=='AV' and first['languages']==['en']
    assert first['coverage']['glyphPair']==0 and first['coverage']['groupPair']==-88
    assert first['coverage']['effective']['status']=='native' and first['coverage']['effective']['value']==0
    assert sum(p['skippedMissing'] for p in values)==1
    assert f.store==before
    assert all('suggestedValue' not in item and 'needsCorrection' not in item for item in items)


def test_ambiguous_unicode_is_skipped_not_guessed(monkeypatch):
    f,a,d,r=fixture(monkeypatch)
    alt=deepcopy(f.glyphs['A']); alt.name='A.alt'; alt.id='alt-id'; f.glyphs['A.alt']=alt
    result=pages(a,d,r)
    assert not [item for p in result for item in p['items']]
    assert sum(p['skippedAmbiguous'] for p in result)==3


def test_large_effective_value_is_not_a_missing_sentinel(monkeypatch):
    f,a,d,r=fixture(monkeypatch)
    f.glyphs['A'].layers['M1'].nextKerningForLayer_direction_=lambda *args:10000000000000.5
    result=pages(a,d,r)
    first=next(item for p in result for item in p['items'])
    assert first['coverage']['effective']==dict(status='native',value=10000000000000.5)


def test_mapping_scan_and_candidate_scan_are_bounded_and_reusable(monkeypatch):
    f,a,d,r=fixture(monkeypatch, [('ZZ',['en'])]*300)
    for i in range(600): f.glyphs[f'noUnicode{i}']=NS(name=f'noUnicode{i}', id=f'id{i}', unicode=None)
    first=page(a,d,r)
    assert first['phase']=='mapping' and first['scannedGlyphs']==256 and not first['items']
    all_pages=pages(a,d,{**r,'cursor':first['nextCursor']})
    assert all_pages[-1]['complete'] and sum(p['scannedCandidates'] for p in all_pages)==300
    repeat=page(a,d,r)
    assert repeat['scannedGlyphs']==0 and repeat['scannedCandidates']==256
    # Reads neither need a saved path nor clean document.
    f.filepath=None; f.parent.isDocumentEdited=lambda:True
    assert page(a,d,r)['scannedGlyphs']==256


def test_cursor_binds_language_master_direction_and_live_document(monkeypatch):
    f,a,d,r=fixture(monkeypatch); first=page(a,d,r)
    cursor=first['nextCursor']; assert cursor
    for changes in (dict(languages=['fr']),dict(master='M2'),dict(direction='RTL')):
        with pytest.raises(BridgeError): page(a,d,dict(r,**changes,cursor=cursor))
    f.parent.changeCount=lambda:1
    with pytest.raises(BridgeError): page(a,d,dict(r,cursor=cursor))


@pytest.mark.parametrize('change',[{'languages':['xx']},{'languages':[]},{'languages':['en','en']},{'direction':'auto'},{'limit':101},{'limit':True},{'apply':True}])
def test_invalid_proof_requests_fail_clearly(monkeypatch,change):
    f,a,d,r=fixture(monkeypatch)
    with pytest.raises(BridgeError): page(a,d,dict(r,**change))


def test_dataset_has_pinned_provenance_and_reproducible_contents():
    dataset=importlib.import_module('glyphs_mcp_protocol.kerning_dataset')
    root=Path(dataset.__file__).parent/'data'/'kerning-pairs'
    meta=json.loads((root/'provenance.json').read_text())
    assert meta['revision']=='b7a0e29ed81a8edee7b4b6cb1935ebf7d29ca611'
    assert meta['license']=='MIT' and len(meta['inputs'])==24
    assert 'André Fuchs' in (root/'LICENSE.md').read_text()
    assert set(dataset.languages())=={'cs','da','de','en','es','et','fi','fr','hr','hu','it','lt','lv','nl','no','pl','pt','ro','se','sk','sl','sq','sv','tr'}
    all_pairs=dataset.candidates(['en','fr'])
    assert all_pairs==dataset.candidates(['fr','en'])
    assert len({row[0] for row in all_pairs})==len(all_pairs)
    assert all(len(pair)==2 and set(tags)<= {'en','fr'} and tags for pair,tags in all_pairs)
    import hashlib
    assert hashlib.sha256((root/'pairs.json').read_bytes()).hexdigest()==meta['normalizedSha256']


def test_compact_proof_bounds_native_reads_and_supports_full_page_replay(monkeypatch, tmp_path):
    from glyphs_mcp_sidecar.jobs import JobStore
    from glyphs_mcp_sidecar.service import ServiceError, SidecarService

    f, adapter, document, selector = fixture(monkeypatch)
    f.store['M1', 0, 'A', 'V'] = 0
    for i in range(1100):
        f.glyphs[f'extra{i}'] = NS(name=f'extra{i}', id=f'id{i}', unicode=None)
    service = SidecarService(adapter, jobs=JobStore(tmp_path), initialize_status=False)
    try:
        def read(request):
            return service.read_entities(document, [request], ['pairs'])[0]['values']

        compact = {**selector, 'detail': 'compact'}
        first = read(compact)
        assert first['items'] == [] and first['complete'] is False
        assert first['scannedGlyphs'] == 4 * 256
        assert read({**selector, 'cursor': first['pageCursor']})['mappedGlyphs'] == 4 * 256
        second = read({**compact, 'cursor': first['nextCursor']})
        full = read({**selector, 'cursor': second['pageCursor']})
        assert second['nextCursor'] == full['nextCursor']
        assert second['items'] == [{
            'characters': 'AV', 'left': 'A', 'right': 'V', 'languages': ['en'],
            'effective': {'status': 'native', 'value': 0}, 'hasException': True, 'hasGroupPair': True,
        }]
        assert full['items'][0]['coverage']['glyphPair'] == 0 and full['provenance']
        for limit in (0, 21, True):
            with pytest.raises(ServiceError, match='Compact proof limit'):
                read({**compact, 'limit': limit})
    finally:
        service.close()


def test_kerning_proof_usage_counts_mcp_responses_and_is_desktop_only(monkeypatch, tmp_path):
    import asyncio
    import httpx
    from glyphs_mcp_sidecar.jobs import JobStore
    from glyphs_mcp_sidecar.server import create_server
    from glyphs_mcp_sidecar.service import SidecarService
    from test_simple_v2_http_route import HEADERS, packet

    _, adapter, document, selector = fixture(monkeypatch)
    token = 'test-token'
    service = SidecarService(adapter, jobs=JobStore(tmp_path), initialize_status=False)
    app = create_server(service, control_token=token).http_app(path='/mcp', stateless_http=True, json_response=True)

    async def exercise():
        async with app.lifespan(app):
            async with httpx.AsyncClient(transport=httpx.ASGITransport(app=app), base_url='http://test') as client:
                async def proof(request):
                    response = await client.post('/mcp', headers=HEADERS, json=packet('tools/call', {
                        'name': 'read_entities', 'arguments': {
                            'document_id': document, 'entities': [request], 'fields': ['pairs'],
                        },
                    }))
                    assert response.status_code == 200
                    return response.json()['result']

                compact = {**selector, 'detail': 'compact'}
                first = await proof(compact)
                values = first['structuredContent']['data'][0]['values']
                replay = dict(selector)
                if values['pageCursor']:
                    replay['cursor'] = values['pageCursor']
                full = await proof(replay)
                followup = await proof({**compact, 'cursor': values['nextCursor']})
                await proof({**selector, 'cursor': values['nextCursor']})
                assert [item['characters'] for item in values['items']] == [
                    item['characters'] for item in full['structuredContent']['data'][0]['values']['items']
                ]
                assert len(first['content'][0]['text']) < len(full['content'][0]['text'])

                query = '/internal/tasks?version=2&includeUsage=1'
                assert (await client.get(query)).status_code == 403
                headers = {'Authorization': 'Bearer ' + token}
                plain = (await client.get('/internal/tasks?version=2', headers=headers)).json()['data']
                assert 'proofUsage' not in plain
                page = (await client.get(query + '&revision=' + plain['revision'], headers=headers)).json()['data']
                assert page['unchanged'] is True
                full_run, compact_run = page['proofUsage']
                assert (compact_run['mode'], compact_run['calls']) == ('compact', 2)
                assert (full_run['mode'], full_run['calls']) == ('full', 2)
                assert full_run['responseBytes'] > compact_run['responseBytes'] > 0
                assert compact_run['estimatedTokens'] == sum(
                    (len(result['content'][0]['text'].encode()) + 3) // 4 for result in (first, followup)
                )

    try:
        asyncio.run(exercise())
    finally:
        service.close()


def test_candidates_are_bounded_immutable_and_shared_across_language_order():
    dataset = api().dataset
    rows = dataset.candidates(['en', 'fr'])
    assert rows is dataset.candidates(['fr', 'en'])
    assert isinstance(rows, tuple) and isinstance(rows[0][1], tuple)
    for language in dataset.languages()[:6]:
        dataset.candidates([language])
    assert dataset._ranked_pairs.cache_info().currsize <= 4


def test_cached_binding_checks_unicode_before_generation_notification(monkeypatch):
    f, adapter, doc, request = fixture(monkeypatch)
    f.parent.isDocumentEdited = lambda: True
    cursor = page(adapter, doc, request)['nextCursor']
    f.glyphs['A'].unicode = '0058'
    with pytest.raises(BridgeError) as error:
        page(adapter, doc, dict(request, cursor=cursor))
    assert error.value.code == 'stale_kerning_cursor'
    assert not any(result['items'] for result in pages(adapter, doc, request))


def test_usage_is_optional_and_counts_escaped_utf8(monkeypatch):
    import asyncio
    from fastmcp.tools.tool import ToolResult
    from mcp.types import CallToolResult
    from glyphs_mcp_sidecar.proof_usage import ProofUsage

    usage = ProofUsage()
    context = NS(message=NS(name='read_entities', arguments={'entities': [{'kind': 'kerning_proof'}]}))
    result = ToolResult(structured_content={'ok': True, 'data': [
        {'values': {'nextCursor': None, 'characters': 'Ń"\\\n'}}]})

    async def deliver(_):
        return result

    assert asyncio.run(usage.on_call_tool(context, deliver)) is result
    encoded = CallToolResult(content=result.content, structuredContent=result.structured_content)
    assert usage.snapshot()[0]['responseBytes'] == len(encoded.model_dump_json(by_alias=True, exclude_none=True).encode())

    def broken(*_):
        raise RuntimeError('metrics unavailable')
    monkeypatch.setattr(usage, '_record', broken)
    assert asyncio.run(usage.on_call_tool(context, deliver)) is result
    result.structured_content = {'ok': True, 'data': []}
    assert asyncio.run(usage.on_call_tool(context, deliver)) is result
    assert len(usage.snapshot()) == 1
