#!/usr/bin/env python3
"""Sincroniza solo los archivos del actualizador en las aplicaciones locales."""
import argparse
from pathlib import Path
import shutil
import sys

source = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--check", action="store_true")
parser.add_argument("apps", nargs="+")
args = parser.parse_args()
failed = False
for app in args.apps:
    root = source.parents[1] / app
    if not app or Path(app).name != app or app == ".." or not (root / "Cargo.toml").is_file():
        parser.error(f"Aplicación no disponible: {app}")
    for path in [source / "Cargo.toml", source / "sign.py", *sorted(source.glob("src/*.rs"))]:
        destination = root / "vendor/rune-updater" / path.relative_to(source)
        if destination.exists() and path.read_bytes() == destination.read_bytes():
            continue
        if args.check:
            failed = True
            print(f"Desactualizado: {destination}", file=sys.stderr)
        else:
            destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(path, destination)
sys.exit(int(failed))
