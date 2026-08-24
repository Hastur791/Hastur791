"""Save raw API responses to disk.

Deye's public field-name docs weren't reachable while building this tool,
so every fetch is saved verbatim under data/. That gives you (and the
`inspect` CLI command) ground truth to check the field-keyword mapping in
analyze.py against, instead of trusting guessed field names blindly.
"""
from __future__ import annotations

import json
from datetime import datetime, timezone
from pathlib import Path

DATA_DIR = Path("data")


def save_snapshot(kind: str, payload: dict, data_dir: Path = DATA_DIR) -> Path:
    data_dir.mkdir(parents=True, exist_ok=True)
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    path = data_dir / f"{kind}_{stamp}.json"
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=False))
    return path


def load_snapshot(path: Path) -> dict:
    return json.loads(Path(path).read_text())
