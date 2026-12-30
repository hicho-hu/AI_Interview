"""Recording safety bounds follow the existing whole-interview retention path.

Minute-sized provider chunks are implementation details, never answer boundaries.
"""

RECORDING_MAX_MS = 7_200_000
RECORDING_MAX_BYTES = 512 * 1024 * 1024
ASR_CHUNK_SECONDS = 60
