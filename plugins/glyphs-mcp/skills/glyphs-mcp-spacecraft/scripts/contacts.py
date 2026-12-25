"""Read-only outline checks in native units. Use resolved, decomposed paths."""
from itertools import product


def intersects(paths, advances, pair, kern=0):
    import pathops
    left, right = pair
    x = advances[left] + kern
    a, b = paths[left], paths[right]
    if a.bounds[2] < x + b.bounds[0]:
        return False
    placed = b.transform(1, 0, 0, 1, x, 0)
    overlap = pathops.op(a, placed, pathops.PathOp.INTERSECTION)
    return abs(overlap.area) > 0.001


def inspect_pairs(paths, advances, effective, margin=0):
    """Yield observed intersections and close approaches. Do not write pair values."""
    if margin < 0 or set(paths) != set(advances):
        raise ValueError("Inconsistent scope")
    for pair in product(paths, repeat=2):
        amount = effective(*pair)
        if amount is None:
            raise ValueError("Unresolved effective kerning")
        if intersects(paths, advances, pair, amount):
            yield pair, "overlap"
        elif margin and intersects(paths, advances, pair, amount - margin):
            yield pair, "clearance"


def interpolate(records, fraction):
    """Blend two compatible fontTools RecordingPen sequences for diagnostic proofs."""
    import pathops
    from fontTools.pens.recordingPen import lerpRecordings
    if not 0 <= fraction <= 1:
        raise ValueError("Outside interval")
    first, second = records
    if len(first) != len(second) or any(
        op != other or len(points) != len(more)
        for (op, points), (other, more) in zip(first, second)
    ):
        raise ValueError("Incompatible contours")
    out = pathops.Path()
    pen = out.getPen()
    for op, args in lerpRecordings(first, second, fraction):
        getattr(pen, op)(*args)
    return out
