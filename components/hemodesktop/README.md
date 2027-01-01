# HemoDesktop framebuffer and offscreen tile reference

Validate a linear GOP framebuffer's physical extent, pixel pitch, backing
length and RGBX/BGRX byte order before any mapping. The separate two-by-two
tile fixture samples packed source pixels, clips signed window origins,
selects opaque layers by z-order and writes individual output pixels into
private packed rows without affecting neighbors.

Run `components/verify` for hosted tests. No actual GOP acquisition, framebuffer
mapping, buffer ownership, hardware video output, physical input or compositor
session is implemented by these models. A future native driver must use
validated firmware handoff information and reserve the framebuffer before use.
