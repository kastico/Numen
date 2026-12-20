#!/usr/bin/env python3
# Contract smoke tests for the platform adapters: each script still runs and
# still prints the JSON shape its QML consumers read. Run: python3 tests/smoke.py
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PLATFORM = ROOT / "platform"
failures = []


def run(*args):
    return subprocess.run(
        [str(PLATFORM / args[0]), *args[1:]],
        capture_output=True, text=True, timeout=60,
    )


def check(name, fn):
    try:
        fn()
        print("ok   %s" % name)
    except Exception as error:  # noqa: BLE001 - report every broken contract
        failures.append(name)
        print("FAIL %s: %s" % (name, error))


def agents():
    data = json.loads(run("agents").stdout)
    assert isinstance(data.get("agents"), list), "agents must be a list"
    for agent in data["agents"]:
        missing = {"id", "name", "pid", "status", "windowPid"} - set(agent)
        assert not missing, "agent entry missing %s" % missing


def system_stats():
    run("system-stats")  # first run only records the CPU sample
    data = json.loads(run("system-stats").stdout)
    assert 0 <= data["cpu"] <= 100, "cpu out of range"
    assert 0 <= data["ram"]["percent"] <= 100, "ram percent out of range"
    assert data["ram"]["totalMb"] > 0, "ram total missing"


def workspace_mode():
    mode = run("workspace-mode", "current").stdout.strip()
    assert mode in ("dwindle", "floating", "scrolling"), "unexpected mode %r" % mode


def action_registry():
    registry = json.loads(run("action", "list").stdout)
    assert isinstance(registry.get("groups"), list), "groups must be a list"
    for group in registry["groups"]:
        assert isinstance(group.get("actions", []), list), "actions must be a list"


def island_config():
    config = json.loads(run("island-config", "get").stdout)
    assert config["badges"] in ("finished", "running", "off"), "badges invalid"
    assert isinstance(config["badgeDuration"], int), "badgeDuration must be int"


def island_widgets():
    data = json.loads(run("island-widgets", "list").stdout)
    assert isinstance(data["widgets"], list), "widgets must be a list"
    assert isinstance(data["available"], list), "available must be a list"


def defaults():
    assert run("defaults", "get", "browser").stdout.strip() != "", "browser unset"


def brightness():
    data = json.loads(run("brightness").stdout)
    assert "available" in data and "percent" in data, "brightness contract changed"


for name, fn in [
    ("agents", agents),
    ("system-stats", system_stats),
    ("workspace-mode", workspace_mode),
    ("action list", action_registry),
    ("island-config", island_config),
    ("island-widgets", island_widgets),
    ("defaults", defaults),
    ("brightness", brightness),
]:
    check(name, fn)

if failures:
    print("\n%d failing contract(s): %s" % (len(failures), ", ".join(failures)))
    sys.exit(1)
print("\nall contracts hold")
