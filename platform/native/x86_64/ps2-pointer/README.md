# PS/2 pointer and focus fixture

A standalone BIOS guest uses a bounded polling i8042 auxiliary-device setup and standard three-byte PS/2 packets. It accepts only auxiliary bytes without parity/timeout status, rejects overflow and invalid synchronization, and clamps the pointer to a bounded coordinate space. The portable HemoDesktop policy updates focus only on a new primary-button press.

QMP injects relative movement and press/release into a real emulated PS/2 controller. The guest must emit RMCU: initialized, moved over the top window without changing focus, clicked to focus, and released with focus preserved. Existing keyboard and GOP fixtures are independent.

This is not a graphical desktop session: the geometry is synthetic, there is no framebuffer rendering or desktop event queue in this fixture, keyboard is disabled during exclusive controller use, and hardware/USB/HID support is not claimed.
