#!/usr/bin/env python3
"""Launch or focus a terminal app: kitty.py [-t] COMMAND [ARG ...]."""

import argparse
import errno
import fcntl
import json
import os
import re
import socket
import subprocess
import sys
import time


SOCKET = "\0mykitty"
LISTEN_ON = "unix:@mykitty"
MAIN_CLASS = "main"
APP_VAR = "launcher_app"
TIMEOUT = 5
PREFIX = b"\x1bP@kitty-cmd"
SUFFIX = b"\x1b\\"


class KittyNotRunning(Exception):
    pass


def remote(command, payload=None):
    request = {"cmd": command, "version": [0, 51, 0], "payload": payload or {}}
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as connection:
        connection.settimeout(TIMEOUT)
        try:
            connection.connect(SOCKET)
        except OSError as error:
            if error.errno in (errno.ENOENT, errno.ECONNREFUSED):
                raise KittyNotRunning from error
            raise
        connection.sendall(PREFIX + json.dumps(request).encode("ascii") + SUFFIX)
        connection.shutdown(socket.SHUT_WR)
        response = bytearray()
        while True:
            chunk = connection.recv(65536)
            if not chunk:
                raise RuntimeError("Kitty closed the socket without a complete response")
            response.extend(chunk)
            if response.endswith(SUFFIX):
                break
    if not response.startswith(PREFIX):
        raise RuntimeError("Invalid response from Kitty")
    result = json.loads(response[len(PREFIX):-len(SUFFIX)])
    if not result.get("ok"):
        raise RuntimeError(result.get("error", "Kitty rejected the request"))
    return result.get("data")


def session_quote(argument):
    # Kitty's session parser supports ANSI-C quoting. Escape all splitlines()
    # separators, so an argument cannot become another session command.
    escaped = []
    for character in argument:
        code = ord(character)
        if character in ("\\", "'"):
            escaped.append("\\" + character)
        elif code < 32 or 127 <= code < 160 or code in (0x2028, 0x2029):
            escaped.append(f"\\u{code:04x}")
        else:
            escaped.append(character)
    return "$'" + "".join(escaped) + "'"


def start_kitty(command, app, tab):
    session = "launch --var " + session_quote(f"{APP_VAR}={app}".replace("$", "$$"))
    session += " -- " + " ".join(map(session_quote, command)) + "\n"
    process = subprocess.Popen(
        ["kitty", "--single-instance", f"--listen-on={LISTEN_ON}",
         "--class", MAIN_CLASS if tab else app, "--session", "-"],
        stdin=subprocess.PIPE,
        start_new_session=True,
    )
    try:
        process.stdin.write(session.encode("utf-8", "surrogateescape"))
    finally:
        process.stdin.close()

    # Only cold startup needs retries. Hold the invocation lock until Kitty is
    # ready, so another invocation cannot launch a duplicate during startup.
    deadline = time.monotonic() + TIMEOUT
    while True:
        try:
            remote("ls")
            return
        except KittyNotRunning:
            status = process.poll()
            if status is not None:
                if status:
                    raise RuntimeError(f"Kitty exited with status {status}")
                return
            if time.monotonic() >= deadline:
                raise RuntimeError("Timed out waiting for Kitty's remote-control socket")
            time.sleep(0.02)


def launch(command, tab=False):
    app = os.path.basename(command[0])
    if not app:
        raise RuntimeError("The command must name an executable")
    pattern = f"^{APP_VAR}$=^{re.escape(app)}$"
    pattern = pattern.replace("\\", "\\\\").replace('"', '\\"')
    payload = {
        "args": command,
        "cwd": os.getcwd(),
        "type": "os-window",
        "os_window_class": app,
        "var": [f"{APP_VAR}={app}"],
        "focus_existing": f'var:"{pattern}"',
    }
    try:
        if tab:
            os_windows = json.loads(remote("ls"))
            main_tab = None
            for os_window in os_windows:
                for kitty_tab in os_window["tabs"]:
                    for window in kitty_tab["windows"]:
                        if window.get("user_vars", {}).get(APP_VAR) == app:
                            remote("focus-window", {"match": f"id:{window['id']}"})
                            return
                    if main_tab is None and os_window["wm_class"] == MAIN_CLASS:
                        main_tab = kitty_tab["id"]
            if main_tab is not None:
                payload.update(type="tab", match=f"id:{main_tab}")
                del payload["os_window_class"]
            else:
                payload["os_window_class"] = MAIN_CLASS
        window_id = remote("launch", payload)
        if payload["type"] == "tab":
            remote("focus-window", {"match": f"id:{window_id}"})
    except KittyNotRunning:
        start_kitty(command, app, tab)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("-t", action="store_true", help="open a new app in the main window as a tab")
    parser.add_argument("command", nargs=argparse.REMAINDER, help="application and its arguments")
    options = parser.parse_args()
    command = options.command
    if command and command[0] == "--":
        command = command[1:]
    if not command:
        parser.error("a command is required")
    try:
        # Also serialize the main-window lookup and creation, not just cold
        # startup. The file is retained: unlinking a flock file creates races.
        runtime = os.environ["XDG_RUNTIME_DIR"]
        with open(os.path.join(runtime, "kitty.py.lock"), "a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            launch(command, options.t)
    except (OSError, RuntimeError, ValueError, KeyError) as error:
        print(f"kitty.py: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
