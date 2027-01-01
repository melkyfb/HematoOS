# Bounded window visibility

Minimize/restore is a separate two-bit mask over the existing trusted
window geometry and stacking state. A hidden window does not receive hit
testing or keyboard focus. Its geometry and stacking order are preserved;
revealed pixels select only a visible layer. Active pointer capture
prevents visibility changes. Restoration does not invent new focus.

The OVMF guest paints and reads back the minimized scene before restoring
it and running the original live pointer test. Hosted tests check overlap,
background, invalid masks and capture. This does not yet wire a minimize
button to the live desktop or implement independent application surfaces.
