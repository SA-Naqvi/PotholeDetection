"""In-process temp-file store for annotated images.

Files live in a temp directory and are garbage-collected by age.
A single-process service so an in-memory index is sufficient.
"""
from __future__ import annotations

import os
import secrets
import tempfile
import threading
import time
from dataclasses import dataclass
from pathlib import Path

from .config import settings


@dataclass
class _Entry:
    path: Path
    mime: str
    created_at: float


class FileStore:
    def __init__(self) -> None:
        self._dir = Path(tempfile.mkdtemp(prefix="pothole_mobile_"))
        self._entries: dict[str, _Entry] = {}
        self._lock = threading.Lock()

    def add(self, suffix: str, mime: str) -> tuple[str, Path]:
        """Reserve a new file id + path. Caller is responsible for writing content."""
        file_id = secrets.token_hex(8)
        path = self._dir / f"{file_id}{suffix}"
        with self._lock:
            self._entries[file_id] = _Entry(
                path=path, mime=mime, created_at=time.time()
            )
        return file_id, path

    def get(self, file_id: str) -> _Entry | None:
        with self._lock:
            entry = self._entries.get(file_id)
        if entry is None or not entry.path.exists():
            return None
        return entry

    def gc(self) -> int:
        """Remove entries older than TTL. Returns count removed."""
        cutoff = time.time() - settings.file_ttl_seconds
        removed = 0
        with self._lock:
            for fid in list(self._entries):
                e = self._entries[fid]
                if e.created_at < cutoff:
                    try:
                        os.unlink(e.path)
                    except FileNotFoundError:
                        pass
                    del self._entries[fid]
                    removed += 1
        return removed


store = FileStore()
