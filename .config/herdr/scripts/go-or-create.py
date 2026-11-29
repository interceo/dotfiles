#!/usr/bin/env python3
"""Focus a Herdr item by its displayed number, or create exactly one item."""

import argparse
import fcntl
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile


def call(*args):
    binary = os.environ.get("HERDR_BIN_PATH") or "herdr"
    result = subprocess.run([binary, *args], check=True, text=True, capture_output=True)
    return json.loads(result.stdout)["result"]


def go_or_create(kind, number):
    workspaces = call("workspace", "list")["workspaces"]
    if kind == "workspace":
        items = workspaces
        id_key = "workspace_id"
        create_args = ["workspace", "create", "--focus"]
    else:
        workspace_id = os.environ.get("HERDR_ACTIVE_WORKSPACE_ID")
        if not workspace_id:
            workspace_id = next(w["workspace_id"] for w in workspaces if w["focused"])
        items = call("tab", "list", "--workspace", workspace_id)["tabs"]
        id_key = "tab_id"
        create_args = ["tab", "create", "--workspace", workspace_id, "--focus"]

    # API numbers stay stable after deletion; shortcuts address list positions.
    existing = items[number - 1] if 1 <= number <= len(items) else None
    if existing is not None:
        call(kind, "focus", existing[id_key])
        return

    cwd = os.environ.get("HERDR_ACTIVE_PANE_CWD")
    if cwd:
        create_args += ["--cwd", cwd]
    call(*create_args)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=("tab", "workspace"))
    parser.add_argument("number", type=int, choices=range(1, 10))
    args = parser.parse_args()
    # Serialize repeated key presses so they cannot both create the same slot.
    socket = os.environ.get("HERDR_SOCKET_PATH", "default")
    session = hashlib.sha256(socket.encode()).hexdigest()[:12]
    runtime = Path(os.environ.get("XDG_RUNTIME_DIR") or tempfile.gettempdir())
    with (runtime / ("herdr-go-or-create-" + session + ".lock")).open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        go_or_create(args.kind, args.number)


if __name__ == "__main__":
    main()
