"""Small, resumable kerning proofs over the existing native read contract."""

CAPABILITY = 'kerning.proof.compact.v1'
NATIVE_CAPABILITY = 'kerning.proof.v1'
DEFAULT_LIMIT = 10
MAX_NATIVE_READS = 4
COUNTS = ('scannedGlyphs', 'scannedCandidates', 'skippedMissing', 'skippedAmbiguous')


def read(read_native, entities, fields, error):
    if len(entities) != 1 or fields != ['pairs']:
        raise error('invalid_request', 'Use one compact kerning_proof selector with fields [pairs]')
    selector = {key: value for key, value in entities[0].items() if key != 'detail'}
    limit = selector.setdefault('limit', DEFAULT_LIMIT)
    if type(limit) is not int or not 1 <= limit <= 20:
        raise error('invalid_request', 'Compact proof limit must be 1–20')

    counts = dict.fromkeys(COUNTS, 0)
    request = dict(selector)
    for _ in range(MAX_NATIVE_READS):
        page_cursor = request.get('cursor')
        values = read_native([request], fields)[0]['values']
        for key in COUNTS:
            counts[key] += values[key]
        next_cursor = values['nextCursor']
        if values['items'] or values['complete'] or not next_cursor:
            break
        # Keep each native request bounded and carry the native scope unchanged.
        request = {**request, 'cursor': next_cursor}

    items = []
    for item in values['items']:
        coverage = item['coverage']
        items.append({
            **{key: item[key] for key in ('characters', 'left', 'right', 'languages')},
            'effective': coverage['effective'],
            'hasException': any(coverage[key] is not None for key in ('glyphPair', 'glyphGroup', 'groupGlyph')),
            'hasGroupPair': coverage['groupPair'] is not None,
        })

    progress = {key: values[key] for key in ('mappedGlyphs', 'totalGlyphs', 'totalCandidates') if key in values}
    return [{
        'entity': {**{key: value for key, value in selector.items() if key != 'cursor'}, 'detail': 'compact'},
        'values': {
            'items': items, 'returned': len(items), 'phase': values['phase'],
            'complete': values['complete'], 'nextCursor': next_cursor,
            'pageCursor': page_cursor, **counts, **progress,
            'claim': 'Unshaped pairs to inspect. Primary Unicode only. Coverage is not a spacing judgement.',
        },
    }]
