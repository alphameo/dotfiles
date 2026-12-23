#!/usr/bin/env python3

import json
import os
import socket
import subprocess
import time

SOCKET_PATH: str = (
    f"{os.environ['XDG_RUNTIME_DIR']}/hypr/"
    f"{os.environ['HYPRLAND_INSTANCE_SIGNATURE']}/.socket2.sock"
)


def hyprctl(*args) -> str:
    return subprocess.check_output(
        ["hyprctl", *args], text=True, stderr=subprocess.PIPE
    ).strip()


def handle_new_window(event) -> None:
    try:
        address = event.split(">>", 1)[1].split(",", 1)[0]

        if not address.startswith("0x"):
            address = "0x" + address

        window: None = None

        for _ in range(20):
            time.sleep(0.05)

            clients = json.loads(hyprctl("-j", "clients"))

            window = next(
                (w for w in clients if w["address"].lower() == address.lower()), None
            )

            if window:
                break

        if not window:
            print(f"Window not found: {address}", flush=True)
            return

        hyprctl("dispatch", f'hl.dsp.focus({{ window = "address:{address}" }})')

        time.sleep(0.1)

        x = window["at"][0] + window["size"][0] // 2
        y = window["at"][1] + window["size"][1] // 2

        hyprctl("dispatch", f"hl.dsp.cursor.move({{ x = {x}, y = {y} }})")

        print(f"Focused {address}, cursor at ({x}, {y})", flush=True)

    except Exception as e:
        print(f"Error: {e}", flush=True)


def main() -> None:
    print("Hyprland window focus listener started", flush=True)

    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
        s.connect(SOCKET_PATH)

        buffer = ""

        while True:
            data: bytes = s.recv(4096)

            if not data:
                break

            buffer += data.decode("utf-8", errors="replace")

            while "\n" in buffer:
                event, buffer = buffer.split("\n", 1)

                if event.startswith("openwindow>>"):
                    handle_new_window(event)


if __name__ == "__main__":
    main()
