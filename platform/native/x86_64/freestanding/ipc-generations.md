# Generation-bound mailbox operations

The existing private buffered IPC calls 8 and 9 accept a nonzero peer PID argument. On send it must match the current destination slot's generation and the destination must be ready or running. On receive it must match the sender recorded with the message. The existing zero-argument fixture semantics remain for compatibility. No external stable ABI is implied.

Validate queue occupancy and record length before any copy. After a successful receive, clear the entire 128-byte slot before publishing the new head; a new process clears the whole private inbox before it becomes READY. Wrong-generation and undersized receives leave the queued record intact. The existing native process fixture now exercises exact peer PIDs and stale generation rejection in both the serial and worker paths.

This is a private two-slot SPSC fixture with a bootstrap-owned lifecycle, not a general IPC capability system, concurrent process retirement protocol, or arbitrary peer routing. The older one-byte IPC calls remain unchanged.
