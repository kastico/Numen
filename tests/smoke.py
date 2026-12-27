#!/usr/bin/env python3
# Contract smoke tests for the platform adapters: each script still runs and
# still prints the JSON shape its QML consumers read. Run: python3 tests/smoke.py
import json
import os
import shutil
import subprocess
import sys
import tempfile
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
        missing = {"id", "name", "pid", "status", "sandbox", "windowPid"} - set(agent)
        assert not missing, "agent entry missing %s" % missing
        assert isinstance(agent["sandbox"], str), "sandbox must be a string"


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


def widgets():
    data = json.loads(run("widgets", "list").stdout)
    assert isinstance(data["available"], list), "available must be a list"


def battery_adapter(script):
    data = json.loads(run(script).stdout)
    assert set(data) == {"percent", "charging"}, "unexpected battery keys %s" % set(data)
    percent = data["percent"]
    assert percent is None or (isinstance(percent, int) and 0 <= percent <= 100), \
        "percent out of range: %r" % percent
    assert isinstance(data["charging"], bool), "charging must be a bool"
    assert percent is not None or data["charging"] is False, "offline device cannot charge"


def mouse_battery():
    battery_adapter("mouse-battery")
    result = run("mouse-battery", "--selftest")
    assert result.returncode == 0, result.stderr


def headset_battery():
    battery_adapter("headset-battery")
    result = run("headset-battery", "--selftest")
    assert result.returncode == 0, result.stderr


def keyboard_battery():
    battery_adapter("keyboard-battery")
    result = run("keyboard-battery", "--selftest")
    assert result.returncode == 0, result.stderr


def defaults():
    assert run("defaults", "get", "browser").stdout.strip() != "", "browser unset"


def brightness():
    data = json.loads(run("brightness").stdout)
    assert "available" in data and "percent" in data, "brightness contract changed"


def night_light():
    data = json.loads(run("night-light").stdout)
    assert isinstance(data.get("available"), bool), "available must be a bool"
    assert isinstance(data.get("enabled"), bool), "enabled must be a bool"
    assert 1000 <= data.get("temperature", 0) <= 20000, "temperature out of range"


def dev_tools():
    data = json.loads(run("dev-tools", "list").stdout)
    assert isinstance(data.get("categories"), list), "categories must be a list"
    for category in data["categories"]:
        for tool in category["tools"]:
            missing = {"id", "name", "kind", "installed", "available"} - set(tool)
            assert not missing, "tool entry missing %s" % missing


def sandbox():
    with tempfile.TemporaryDirectory() as data:
        env = dict(os.environ, XDG_DATA_HOME=data)
        listing = subprocess.run([str(PLATFORM / "sandbox"), "list", "--json"], env=env,
                                 capture_output=True, text=True, timeout=30)
        assert listing.returncode == 0, listing.stderr
        assert json.loads(listing.stdout)["sandboxes"] == [], "fresh sandbox list must be empty"
        if not shutil.which("bwrap"):
            return
        result = subprocess.run(
            [str(PLATFORM / "sandbox"), "shell", "smoke", "--", "sh", "-c",
             'test "$HOME" != /work && touch "$HOME/ok" && touch /work/ok'],
            env=env, capture_output=True, text=True, timeout=60,
        )
        assert result.returncode == 0, result.stderr
        root = Path(data) / "numen" / "sandboxes" / "smoke"
        assert (root / "home" / "ok").exists(), "sandbox home must be writable"
        assert (root / "work" / "ok").exists(), "sandbox work must be writable"

        def sandbox(*args):
            return subprocess.run([str(PLATFORM / "sandbox"), *args], env=env,
                                  capture_output=True, text=True, timeout=30)

        shared = Path(data) / "shared"
        shared.mkdir()
        assert sandbox("share", "smoke", str(shared)).returncode == 0, "share failed"
        shown = json.loads(sandbox("show", "smoke", "--json").stdout)
        assert shown["shares"] and shown["shares"][0]["mode"] == "ro", "share not recorded"
        assert isinstance(shown["running"], list), "running must be a list"
        assert isinstance(shown["installed"], list), "installed must be a list"
        assert isinstance(shown["permissions"]["writable"], list), "writable permissions missing"
        assert shown["permissions"]["capabilities"] == [], "sandbox must drop capabilities"
        sandbox("network", "smoke", "off")
        shown = json.loads(sandbox("show", "smoke", "--json").stdout)
        assert shown["offline"] is True, "network off not recorded"
        assert sandbox("unshare", "smoke", str(shared)).returncode == 0, "unshare failed"
        shown = json.loads(sandbox("show", "smoke", "--json").stdout)
        assert shown["shares"] == [], "unshare did not drop the mount"
        sandbox("gui", "smoke", "on")
        shown = json.loads(sandbox("show", "smoke", "--json").stdout)
        assert shown["gui"] is True, "gui share not recorded"
        sandbox("gui", "smoke", "off")
        sandbox("start", "smoke")
        try:
            shown = json.loads(sandbox("show", "smoke", "--json").stdout)
            assert shown["session"]["running"] is True, "headless session did not start"
        finally:
            sandbox("stop", "smoke")
        shown = json.loads(sandbox("show", "smoke", "--json").stdout)
        assert shown["session"]["running"] is False, "headless session did not stop"


def sessions():
    data = json.loads(run("sessions").stdout)
    assert isinstance(data.get("sessions"), list), "sessions must be a list"
    for session in data["sessions"]:
        missing = {"id", "type", "name", "exec", "desktops"} - set(session)
        assert not missing, "session entry missing %s" % missing
        assert session["type"] in ("wayland", "x11"), "unexpected type %r" % session["type"]


def extension_template():
    template = run("extension", "template").stdout.strip()
    assert Path(template).is_dir(), "extension template path missing"
    with tempfile.TemporaryDirectory() as config:
        env = dict(os.environ, XDG_CONFIG_HOME=config)
        result = subprocess.run(
            [str(PLATFORM / "extension"), "new", "demo.test", "Demo Test", "--no-enable"],
            env=env, capture_output=True, text=True, timeout=30,
        )
        assert result.returncode == 0, result.stderr
        folder = Path(config) / "numen" / "extensions" / "demo.test"
        manifest = json.loads((folder / "manifest.json").read_text())
        assert manifest["id"] == "demo.test" and manifest["name"] == "Demo Test"
        assert manifest["entryPoints"]["barWidget"] == "BarWidget.qml"
        assert (folder / "BarWidget.qml").is_file(), "extension widget missing"


for name, fn in [
    ("agents", agents),
    ("system-stats", system_stats),
    ("workspace-mode", workspace_mode),
    ("action list", action_registry),
    ("widgets", widgets),
    ("mouse battery", mouse_battery),
    ("headset battery", headset_battery),
    ("keyboard battery", keyboard_battery),
    ("defaults", defaults),
    ("brightness", brightness),
    ("night-light", night_light),
    ("dev-tools", dev_tools),
    ("sandbox", sandbox),
    ("sessions", sessions),
    ("extension template", extension_template),
]:
    check(name, fn)

if failures:
    print("\n%d failing contract(s): %s" % (len(failures), ", ".join(failures)))
    sys.exit(1)
print("\nall contracts hold")
