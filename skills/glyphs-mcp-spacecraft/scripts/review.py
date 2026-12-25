"""Local, read-only Spacecraft 2 adapter. Supply one approved setting per process."""
import argparse
import hashlib
import json
import logging
import sys
from importlib.resources import files
from pathlib import Path

EXTENDED = "a88928c5727fe514178b8342eceb3f79ab2bf01955d6df2a95c82d553677552f"
LOCALIZED = "0f6dd25967616d026a98d6dad035978205aabbaf342c45f3bb2aaa166baa17fa"


def load_engine(package):
    """Verify the complete local runtime before importing anything from it."""
    package = Path(package).resolve(strict=True)
    digest = hashlib.sha256(package.read_bytes()).hexdigest()
    if digest not in (EXTENDED, LOCALIZED):
        raise ValueError("Unverified package")
    if any(n.split(".")[0] == "spacecraft2_local" for n in sys.modules):
        raise RuntimeError("Use a clean Python process")
    sys.path.insert(0, str(package))
    from spacecraft2_local import spacecraft2_localized as local
    if not local.__file__.startswith(str(package) + "/"):
        raise ValueError("Unexpected module source")
    weights = local.ui.runtime.load(files("spacecraft2_local") / "weights")
    if digest == EXTENDED:
        from spacecraft2_local import spacecraft2_extension_guard as guard

    def inspect(raw, axes=None, language="en"):
        axes = {} if axes is None else axes
        if digest == EXTENDED:
            report = guard.review(weights, raw, axes, language)
        else:
            report = local.protect(raw, axes, language, local.ui.edit(weights, raw, axes, language))
        if (report["source_sha"] != hashlib.sha256(raw).hexdigest()
                or report["axes"] != axes or report["language"] != language
                or not report["read_only"] or report["guides"] != "HOno"):
            raise ValueError("Inconsistent review")
        return report
    return inspect


def changes(report, phase):
    """Never use the raw proposal column. Preserve holds and distinguish absent pairs."""
    if phase not in ("spacing", "kerning"):
        raise ValueError("Unknown phase")
    result = []
    for row in report[phase]:
        if row["status"] != "review":
            continue
        if phase == "spacing":
            if row["letter"] not in report["guides"]:
                result.append([row["letter"], row["move_x"], row["width"]])
        elif row["original"] is not None and row["reviewed"] != row["original"]:
            result.append([row["pair"], row["original"], row["reviewed"]])
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("package", type=Path)
    parser.add_argument("setting", type=Path)
    parser.add_argument("phase", choices=("spacing", "kerning"))
    parser.add_argument("--language", default="en")
    parser.add_argument("--axis", action="append", default=[])
    args = parser.parse_args()
    logging.disable(logging.CRITICAL)
    try:
        axes = {t: float(v) for t, v in (s.split("=", 1) for s in args.axis)}
        if len(axes) != len(args.axis) or any(len(t) != 4 for t in axes):
            raise ValueError()
        report = load_engine(args.package)(args.setting.read_bytes(), axes, args.language)
        print(json.dumps(dict(model=report["model"], phase=args.phase,
                              held=sum(r["status"] != "review" for r in report[args.phase]),
                              review=changes(report, args.phase)), allow_nan=False))
    except Exception:
        parser.exit(1, "Local review failed. Check package, dependencies, setting and axes.\n")


if __name__ == "__main__":
    main()
