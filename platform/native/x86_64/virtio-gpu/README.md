# Modern VirtIO-gpu PCI discovery gate

The standalone Blood fixture discovers exactly one QEMU modern GPU
(Vendor 1af4, Device 1050) on PCI bus zero. It walks the bounded,
cycle-checked capability list and verifies the common, notify, ISR and
device capability descriptors, including configuration-space bounds,
BAR index and aperture offset/length arithmetic. It does not trust or
map any BAR, and checks that the PCI command register has not changed.

Run `BLOOD_SOURCE=/path/to/pinned/blood ./verify` in this directory.
The dedicated QEMU CI exercises no GPU, one at each of two slots, and
two matching GPUs. This is a read-only transport discovery proof,
not a graphics driver that can display pixels. Feature negotiation,
actual BAR sizing/mapping, DMA ownership, control virtqueue,
GET_DISPLAY_INFO, resource creation and scanout remain follow-ups.
