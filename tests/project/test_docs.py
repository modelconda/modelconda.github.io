"""The site must not depend on external diagram rendering."""

import runpy
from pathlib import Path


def test_docs_use_local_mermaid() -> None:
    root = Path(__file__).resolve().parents[2]
    config = runpy.run_path(str(root / "docs" / "conf.py"))
    assert config["html_theme"] == "shibuya"
    assert config["html_theme_options"]["show_ai_links"] is False
    assert "github_url" not in config["html_theme_options"]
    assert config["mermaid_use_local"] == "mermaid/mermaid.esm.min.mjs"
    assert "sphinxcontrib.mermaid" in config["extensions"]


def test_recordings_embed_gifs() -> None:
    root = Path(__file__).resolve().parents[2]
    config = runpy.run_path(str(root / "docs" / "conf.py"))
    for name in ("first-model",):
        embed = config["myst_substitutions"][f"{name.replace('-', '_')}_demo"]
        assert f"../../{name}.gif" in embed
        assert "<img " in embed
        assert "<video" not in embed
