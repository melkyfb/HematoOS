"""Send actual QEMU PS/2 relative motion and button input to the guest."""
import json
from pathlib import Path
import subprocess
import sys
import time

image, log = sys.argv[1], Path(sys.argv[2])
args = ["qemu-system-x86_64", "-machine", "pc", "-accel", "tcg", "-m", "64M",
        "-nodefaults", "-device", "VGA", "-display", "none", "-no-reboot",
        "-nic", "none", "-boot", "c", "-drive", f"file={image},format=raw,if=ide",
        "-debugcon", f"file:{log}", "-qmp", "stdio"]
with subprocess.Popen(args, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True) as vm:
    def command(name, **arguments):
        vm.stdin.write(json.dumps({"execute": name, "arguments": arguments}) + "\n")
        vm.stdin.flush()
        while True:
            response = json.loads(vm.stdout.readline())
            if "error" in response:
                raise RuntimeError(response)
            if "return" in response:
                return response["return"]

    def expect(expected):
        deadline = time.monotonic() + 5
        while time.monotonic() < deadline:
            data = log.read_bytes() if log.exists() else b""
            if data == expected:
                return
            if not expected.startswith(data):
                raise RuntimeError((expected, data))
            time.sleep(0.02)
        raise RuntimeError((expected, log.read_bytes() if log.exists() else b""))

    try:
        assert "QMP" in json.loads(vm.stdout.readline())
        command("qmp_capabilities")
        expect(b"R")
        command("input-send-event", events=[{"type": "rel", "data": {"axis": "x", "value": 16}}])
        expect(b"RM")
        command("input-send-event", events=[{"type": "btn", "data": {"down": True, "button": "left"}}])
        expect(b"RMC")
        command("input-send-event", events=[{"type": "btn", "data": {"down": False, "button": "left"}}])
        expect(b"RMCU")
        command("input-send-event", events=[{"type": "key", "data": {"down": True, "key": {"type": "qcode", "data": "a"}}}])
        expect(b"RMCUK")
        command("input-send-event", events=[{"type": "key", "data": {"down": False, "key": {"type": "qcode", "data": "a"}}}])
        expect(b"RMCUKJ")
        print("PASS: real PS/2 motion, click and keyboard make/break dispatched in FIFO order to focus")
    finally:
        vm.terminate()
        vm.wait(timeout=5)
