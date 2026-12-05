from pathlib import Path


def test_dependabot_config_covers_backend_actions_android() -> None:
    root = Path(__file__).resolve().parents[2]
    config = (root / ".github" / "dependabot.yml").read_text(encoding="utf-8")
    assert "package-ecosystem: \"pip\"" in config
    assert "directory: \"/backend\"" in config
    assert "package-ecosystem: \"github-actions\"" in config
    assert "package-ecosystem: \"gradle\"" in config
    assert "directory: \"/mobile/android\"" in config
    # Cloudflare Containers Worker has package-lock.json; cover that npm directory only.
    assert "package-ecosystem: \"npm\"" in config
    assert "directory: \"/infra/cloudflare/hiair-api\"" in config
    # web/ still has no package.json — do not invent a web npm Dependabot entry.
    assert "directory: \"/web\"" not in config
