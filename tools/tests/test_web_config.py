"""Tablet için gereken web ayarlarının yanlışlıkla silinmediğini denetler."""

import json
from pathlib import Path

WEB = Path(__file__).resolve().parents[2] / "app" / "web"


def test_manifest_opens_fullscreen_landscape():
    manifest = json.loads((WEB / "manifest.json").read_text(encoding="utf-8"))
    assert manifest["display"] == "fullscreen"
    assert manifest["orientation"] == "landscape"


def test_page_is_not_indexed():
    assert 'name="robots" content="noindex' in (WEB / "index.html").read_text(encoding="utf-8")
