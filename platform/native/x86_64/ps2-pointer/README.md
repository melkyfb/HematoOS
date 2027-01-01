# PS/2 pointer and focus fixture

A standalone BIOS guest uses a bounded polling i8042 auxiliary-device setup and standard three-byte PS/2 packets. It accepts only auxiliary bytes without parity/timeout status, rejects overflow and invalid synchronization, and clamps the pointer to a bounded coordinate space. The portable HemoDesktop policy updates focus only on a new primary-button press.

QMP injects relative movement and press/release into a real emulated PS/2 controller. The guest must emit RMCU: initialized, moved over the top window without changing focus, clicked to focus, and released with focus preserved. Existing keyboard and GOP fixtures are independent.

This is not a graphical desktop session: the geometry is synthetic, there is no framebuffer rendering or desktop event queue in this fixture, keyboard is disabled during exclusive controller use, and hardware/USB/HID support is not claimed.

## Ordered input queue

The later RMCUKJ smoke enables keyboard after exclusive controller setup and multiplexes auxiliary and keyboard bytes without dropping valid bytes from the other source. A portable three-entry FIFO validates event shape, rejects overflow and preserves motion, press, release and keyboard edges. The guest drains the three mouse events in order, then routes an actual QMP-injected scan-set-1 A make/break pair to the focused synthetic window. Keyboard decoding is deliberately limited to that fixture key, interrupts remain disabled, and this is still not an integrated graphical desktop.

## Window manager input fixture

A separate QMP run with debug-port readback 234 exercises the Blood two-window state machine on a fixed 64x48 logical desktop. Press a title, raise the hit window, capture the pointer and drag across overlap; release drops capture, and a later press raises the other window. The exact marker is RMCDUPBJ. Hosted tests cover clipping, invalid state, body/background presses and focus preservation. The original FIFO/keyboard run is retained. This validates geometry and dispatch, not screen rendering, separate application-owned surfaces, or physical device support.
