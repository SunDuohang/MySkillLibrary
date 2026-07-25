"""Batch math-OCR: formula PNGs -> LaTeX data file (imageNN|||latex).

Pure-script route, step 1 (option A). Uses pix2tex (LaTeX-OCR) locally.
Output feeds gen.ps1 -> pandoc, identical to the multimodal route.

Examples
--------
  python ocr_batch.py                                   # all PNGs in project root
  python ocr_batch.py --limit 3 --out _build/sample.txt # first 3, safe sample file
  python ocr_batch.py --only image13,image31,image84    # specific images

Note (Windows): if `python` opens the Store or exits with no output it is the
App Execution Alias stub; call the real interpreter by full path, e.g.
  & 'D:\\ProgramData\\anaconda\\python.exe' ocr_batch.py --limit 3
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
ROOT = SCRIPT_DIR.parent


def num_key(stem: str) -> int:
    """Sort key: numeric part of a name like 'image84' -> 84."""
    digits = "".join(ch for ch in stem if ch.isdigit())
    return int(digits) if digits else 0


def parse_args() -> argparse.Namespace:
    ap = argparse.ArgumentParser(description="Batch OCR formula PNGs to a LaTeX data file.")
    ap.add_argument("--img-dir", default=str(ROOT),
                    help="folder containing *.png (default: project root)")
    ap.add_argument("--out", default=str(SCRIPT_DIR / "formulas_data_ocr.txt"),
                    help="output data file (default: _build/formulas_data_ocr.txt)")
    ap.add_argument("--limit", type=int, default=0, help="only the first N images (0 = all)")
    ap.add_argument("--only", default="", help="comma-separated stems, e.g. image13,image31")
    return ap.parse_args()


def select_images(img_dir: Path, limit: int, only: str) -> list[Path]:
    pngs = sorted(img_dir.glob("*.png"), key=lambda p: num_key(p.stem))
    if only:
        wanted = {s.strip() for s in only.split(",") if s.strip()}
        pngs = [p for p in pngs if p.stem in wanted]
    if limit > 0:
        pngs = pngs[:limit]
    return pngs


def main() -> int:
    args = parse_args()
    img_dir = Path(args.img_dir)
    if not img_dir.is_dir():
        print(f"[error] image dir not found: {img_dir}", file=sys.stderr)
        return 2

    pngs = select_images(img_dir, args.limit, args.only)
    if not pngs:
        print(f"[error] no PNG matched in {img_dir}", file=sys.stderr)
        return 2

    # Heavy deps imported lazily so --help works without them installed.
    try:
        from PIL import Image
        from pix2tex.cli import LatexOCR
    except ImportError as exc:
        print(f"[error] missing dependency: {exc}\n"
              f'        install with: python -m pip install "pix2tex[cli]"', file=sys.stderr)
        return 3

    model = LatexOCR()
    results: list[str] = []
    for p in pngs:
        try:
            latex = model(Image.open(p)).strip()
        except Exception as exc:  # noqa: BLE001 - CLI resilience: skip a bad image, keep going
            print(f"[skip] {p.name}: {exc}", file=sys.stderr)
            continue
        results.append(f"{p.stem}|||{latex}")
        print(f"[ok] {p.stem} -> {latex}")

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n".join(results) + "\n", encoding="utf-8")
    print(f"\nWrote {len(results)} entries -> {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
