#!@python@
"""Focus an existing app window after a notification action, preserving native activation."""
import json
import html
import os
from pathlib import Path
import re
import socket
import subprocess
import sys
import tempfile
import time

CLASSES = {
    "herdr": re.compile(r"herdr", re.I),
    "telegram": re.compile(r"org\.telegram\.desktop|TelegramDesktop|Telegram", re.I),
    "firefox": re.compile(r"firefox", re.I),
}
HYPRCTL = "/run/current-system/sw/bin/hyprctl"


def herdr_call(socket_path, method, **params):
    """Use explicit targets; the notification daemon has no Herdr pane context."""
    with socket.socket(socket.AF_UNIX) as connection:
        connection.settimeout(2)
        connection.connect(str(socket_path))
        request = {"id": "notification-focus", "method": method, "params": params}
        connection.sendall((json.dumps(request) + "\n").encode())
        with connection.makefile("rb") as stream:
            response = json.loads(stream.readline(8 * 1024 * 1024))
    if "error" in response:
        raise ValueError(response["error"])
    return response["result"]


def herdr_target(snapshot, body):
    # Herdr 0.9.5: "<workspace label> · <sidebar position> [· <tab label>]".
    # Compare whole contexts: labels can themselves contain the separator, and
    # public workspace/tab numbers can differ from their sidebar positions.
    body = html.unescape(body)
    matches = []
    for position, workspace in enumerate(snapshot["workspaces"], 1):
        context = f'{workspace["label"]} · {position}'
        tabs = [tab for tab in snapshot["tabs"]
                if tab["workspace_id"] == workspace["workspace_id"]]
        for tab in tabs:
            expected = context + (f' · {tab["label"]}' if len(tabs) > 1 else "")
            if body == expected:
                panes = [pane for pane in snapshot["panes"]
                         if pane["tab_id"] == tab["tab_id"]]
                target = {"tab_id": tab["tab_id"]}
                # The text contains no pane ID. Never guess between split panes.
                if len(panes) == 1:
                    target.update(pane_id=panes[0]["pane_id"],
                                  terminal_id=panes[0]["terminal_id"])
                matches.append(target)
    return matches[0] if len(matches) == 1 else None


def herdr_notification(remember=False):
    runtime = Path(os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}"))
    cache = runtime / "herdr-notification-targets"
    cache.mkdir(mode=0o700, exist_ok=True)
    notification_id = os.environ.get("SWAYNC_ID", "")
    if not notification_id.isdecimal():
        return
    entry = cache / (notification_id + ".json")
    identity = {key: os.environ.get(key, "")
                for key in ("SWAYNC_TIME", "SWAYNC_SUMMARY", "SWAYNC_BODY")}
    if remember:
        # Clear replaced notifications even when their new text has no target.
        entry.unlink(missing_ok=True)
        for old in cache.glob("*.json"):
            try:
                if time.time() - old.stat().st_mtime > 7 * 86400:
                    old.unlink(missing_ok=True)
            except FileNotFoundError:
                pass
        socket_path = Path.home() / ".config/herdr/herdr.sock"
        server = socket_path.stat()
        snapshot = herdr_call(socket_path, "session.snapshot")["snapshot"]
        target = herdr_target(snapshot, identity["SWAYNC_BODY"])
        if target is None:
            return
        target.update(identity=identity, socket=str(socket_path),
                      server=[server.st_dev, server.st_ino, server.st_ctime_ns])
        # The action callback must not read a partially written receive record.
        with tempfile.NamedTemporaryFile(mode="w", dir=cache, delete=False) as output:
            temporary = Path(output.name)
            json.dump(target, output)
        temporary.replace(entry)
        return
    if not entry.exists():
        return  # Old/actionless/custom notices only raise the existing window.
    target = json.loads(entry.read_text())
    if target["identity"] != identity:
        return
    socket_path = Path(target["socket"])
    server = socket_path.stat()
    if target["server"] != [server.st_dev, server.st_ino, server.st_ctime_ns]:
        return  # IDs can be reused after a server restart.
    snapshot = herdr_call(socket_path, "session.snapshot")["snapshot"]
    if "pane_id" in target:
        pane = next((pane for pane in snapshot["panes"]
                     if pane["terminal_id"] == target["terminal_id"]), None)
        if pane is not None:
            # Follow a moved pane by its terminal identity, not its old address.
            herdr_call(socket_path, "pane.focus", pane_id=pane["pane_id"])
    elif any(tab["tab_id"] == target["tab_id"] for tab in snapshot["tabs"]):
        herdr_call(socket_path, "tab.focus", tab_id=target["tab_id"])


def call(instance, *args):
    result = subprocess.run(
        [HYPRCTL, "-i", instance, *args], capture_output=True, text=True,
        timeout=2, check=True,
    )
    return result.stdout


def select_window(clients, app):
    candidates = [w for w in clients if w.get("mapped") and
                  CLASSES[app].fullmatch(w.get("class", ""))]
    # Use native activation's choice when it already focused an app window.
    return min(candidates, key=lambda w: w.get("focusHistoryID", 999999)
               if w.get("focusHistoryID", -1) >= 0 else 999999, default=None)


def main():
    if sys.argv[1:] == ["--remember-herdr"]:
        herdr_notification(remember=True)
        return 0
    if len(sys.argv) != 2 or sys.argv[1] not in CLASSES:
        return 2
    # SwayNC still emits ActionInvoked: let Telegram/Firefox choose their own
    # window/chat/tab before falling back to the most recently focused window.
    time.sleep(0.2)
    if sys.argv[1] == "herdr":
        try:
            herdr_notification()
        except (OSError, ValueError, KeyError) as error:
            print(f"Herdr notification target unavailable: {error}", file=sys.stderr)
    runtime = Path(os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}"))
    instances = []
    preferred = os.environ.get("HYPRLAND_INSTANCE_SIGNATURE")
    if preferred:
        instances.append(preferred)
    for sock in sorted((runtime / "hypr").glob("*/.socket.sock"),
                       key=lambda p: p.stat().st_mtime, reverse=True):
        if sock.parent.name not in instances:
            instances.append(sock.parent.name)
    for instance in instances:
        try:
            clients = json.loads(call(instance, "-j", "clients"))
        except (OSError, ValueError, subprocess.SubprocessError):
            continue  # Old session environment or stale socket after relogin.
        window = select_window(clients, sys.argv[1])
        if window is None:
            return 0  # Never launch a second application or switch to an empty workspace.
        # Close the notification panel even for Herdr's actionless notify-send.
        try:
            subprocess.run(["swaync-client", "--close-panel", "--skip-wait"],
                           capture_output=True, timeout=2, check=False)
        except (OSError, subprocess.SubprocessError):
            pass
        address = window.get("address", "")
        if not re.fullmatch(r"0x[0-9a-fA-F]+", address):
            return 1
        call(instance, "dispatch", 'hl.dsp.focus({ window = "address:' + address + '" })')
        return 0
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        print(f"Notification focus failed: {error}", file=sys.stderr)
        sys.exit(1)
