"""Placeholder test: proves that the package is installed and importable."""

import agent_api


def test_package_is_importable() -> None:
    assert agent_api.__name__ == "agent_api"
