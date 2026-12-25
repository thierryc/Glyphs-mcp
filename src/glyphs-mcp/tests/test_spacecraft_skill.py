"""Verify model trust, held proposals and separate spacing and kerning phases."""
import importlib.util
from pathlib import Path

import pytest


def helper(name):
    root = Path(__file__).resolve().parents[3]
    path = root / "skills" / "glyphs-mcp-spacecraft" / "scripts" / (name + ".py")
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def test_untrusted_runtime_is_never_imported(tmp_path):
    bad = tmp_path / "model.pyz"
    bad.write_bytes(b"unverified")
    with pytest.raises(ValueError, match="Unverified"):
        helper("review").load_engine(bad)


def test_only_reviewed_changes_survive():
    changes = helper("review").changes
    report = dict(guides="HOno", spacing=[
        dict(letter="j", status="contact", move_x=-30, width=320),
        dict(letter="H", status="review", move_x=2, width=500),
        dict(letter="q", status="review", move_x=-3, width=450),
    ], kerning=[
        dict(pair="To", original=-30, proposal=-80, reviewed=-34, status="review"),
        dict(pair="AV", original=0, reviewed=0, status="review"),
        dict(pair="VA", original=None, reviewed=-80, status="review"),
        dict(pair="qj", original=0, reviewed=50, status="contact"),
    ])
    assert changes(report, "spacing") == [["q", -3, 450]]
    assert changes(report, "kerning") == [["To", -30, -34]]
    with pytest.raises(ValueError):
        changes(report, "unknown")


def test_repeat_and_interpolation():
    pytest.importorskip("pathops")
    pytest.importorskip("fontTools.pens.recordingPen")
    mod = helper("contacts")
    def box(x):
        return [("moveTo", ((x, 0),)), ("lineTo", ((x + 30, 0),)),
                ("lineTo", ((x + 30, 30),)), ("lineTo", ((x, 30),)), ("closePath", ())]
    p = mod.interpolate((box(0), box(10)), 0.5)
    assert p.bounds[0] == 5
    assert list(mod.inspect_pairs({"a": p}, {"a": 29}, lambda a,b: 0)) == [(("a","a"),"overlap")]
    assert not list(mod.inspect_pairs({"a": p}, {"a": 29}, lambda a,b: 4))
    with pytest.raises(ValueError):
        mod.interpolate((box(0), box(0)[:-1]), 0.5)
