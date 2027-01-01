"""Exercise a real QEMU PS/2 mouse and capture the resulting GOP pixels."""
import json
from pathlib import Path
import subprocess
import sys
import time

code, variables, esp, debug, scratch = sys.argv[1:6]
demo = sys.argv[6:] == ['--demo']
log = Path(debug)
root = Path(scratch)
args = ["qemu-system-x86_64", "-machine", "q35", "-accel", "tcg", "-m", "128M",
        "-nodefaults", "-device", "VGA", "-display", "none", "-no-reboot",
        "-nic", "none", "-boot", "order=c",
        "-drive", f"if=pflash,format=raw,readonly=on,file={code}",
        "-drive", f"if=pflash,format=raw,file={variables}",
        "-drive", f"if=virtio,format=raw,readonly=on,file=fat:ro:{esp}",
        "-chardev", f"file,id=debug,path={log}", "-device",
        f"isa-debugcon,chardev=debug,iobase=233,readback={234 if demo else 233}", "-qmp", "stdio"]
with subprocess.Popen(args, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True) as vm:
    def command(name, **arguments):
        vm.stdin.write(json.dumps({"execute": name, "arguments": arguments}) + "\n")
        vm.stdin.flush()
        while True:
            line = vm.stdout.readline()
            if not line:
                raise RuntimeError("QMP closed")
            response = json.loads(line)
            if "error" in response:
                raise RuntimeError(response)
            if "return" in response:
                return response["return"]

    def expect(expected, timeout=10):
        deadline = time.monotonic() + timeout
        while time.monotonic() < deadline:
            data = log.read_bytes() if log.exists() else b""
            if data == expected:
                return
            if not expected.startswith(data):
                raise RuntimeError((expected, data))
            time.sleep(0.02)
        raise RuntimeError((expected, log.read_bytes() if log.exists() else b""))

    def move(dx, dy):
        command("input-send-event", events=[
            {"type": "rel", "data": {"axis": "x", "value": dx}},
            {"type": "rel", "data": {"axis": "y", "value": dy}}])

    def button(down):
        command("input-send-event", events=[{"type": "btn", "data": {"down": down, "button": "left"}}])

    def key(name, down):
        command("input-send-event", events=[{"type": "key", "data": {
            "down": down, "key": {"type": "qcode", "data": name}}}])

    def screenshot(name, samples):
        path = root / (name + ".ppm")
        command("screendump", filename=str(path))
        with path.open("rb") as stream:
            assert stream.readline().strip() == b"P6"
            width, height = map(int, stream.readline().split())
            assert stream.readline().strip() == b"255" and width >= 256 and height >= 192
            pixels = stream.read()
            assert len(pixels) == width * height * 3
        for x, y, expected in samples:
            offset = ((y * 4 + 1) * width + x * 4 + 1) * 3
            actual = tuple(pixels[offset:offset+3])
            assert actual == expected, (name, x, y, expected, actual)

    try:
        assert "QMP" in json.loads(vm.stdout.readline())
        command("qmp_capabilities")
        expect(b"R", 35)
        screenshot("initial", [(8, 12, (160, 40, 70)), (26, 18, (40, 120, 160))])
        if demo:
            move(-8, -10); expect(b"RE")
            button(True); expect(b"REE")
            move(16, 8); expect(b"REEE")
            screenshot("demo-drag", [(8, 12, (20, 30, 40)), (26, 18, (160, 40, 70))])
            button(False); expect(b"REEEE")
            move(6, -4); expect(b"REEEEE")
            button(True); expect(b"REEEEEE")
            button(False); expect(b"REEEEEEE")
            screenshot("demo-restacked", [(26, 18, (40, 120, 160))])
            # Continue after the scripted milestones; the demo must not halt.
            move(20, 20); expect(b"REEEEEEEE")
            screenshot("demo-continued", [(26, 18, (40, 120, 160)), (50, 30, (255, 255, 255))])
            key("tab", True); expect(b"REEEEEEEEE")
            key("tab", False)
            screenshot("demo-keyboard-first", [(26, 18, (160, 40, 70))])
            key("tab", True); expect(b"REEEEEEEEEE")
            key("tab", False)
            screenshot("demo-keyboard-second", [(26, 18, (40, 120, 160))])
            key("m", True); expect(b"R" + b"E" * 11)
            key("m", False)
            screenshot("demo-minimized", [(26, 18, (160, 40, 70)), (46, 14, (20, 30, 40))])
            key("r", True); expect(b"R" + b"E" * 12)
            key("r", False)
            screenshot("demo-restored", [(26, 18, (160, 40, 70)), (46, 14, (40, 120, 160))])
            print("PASS: persistent keyboard focus, minimize and restore with scanout verification")
            sys.exit(0)
        move(-8, -10); expect(b"RM")
        button(True); expect(b"RMC")
        move(16, 8); expect(b"RMCD")
        screenshot("drag", [(8, 12, (20, 30, 40)), (26, 18, (160, 40, 70))])
        button(False); expect(b"RMCDU")
        move(6, -4); expect(b"RMCDUP")
        button(True); expect(b"RMCDUPB")
        button(False); expect(b"RMCDUPBJGOPS")
        screenshot("restacked", [(26, 18, (40, 120, 160)), (8, 12, (20, 30, 40))])
        print("PASS: actual QEMU PS/2 events and independent scanout pixel samples")
    finally:
        vm.terminate()
        vm.wait(timeout=5)
