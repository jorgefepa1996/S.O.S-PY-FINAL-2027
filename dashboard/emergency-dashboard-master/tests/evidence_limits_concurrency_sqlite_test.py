#!/usr/bin/env python3
"""SQLite-level regression for the evidence quota transaction semantics.

This validates SQLite locking/rollback behavior used by the Node method. It is
not a substitute for running the Node sqlite3 integration test in CI.
"""
import os
import sqlite3
import tempfile
import threading


def create_schema(conn):
    conn.executescript("""
    PRAGMA foreign_keys = ON;
    CREATE TABLE emergencies (id TEXT PRIMARY KEY);
    CREATE TABLE emergency_evidence (
      id TEXT PRIMARY KEY, client_evidence_id TEXT UNIQUE,
      emergency_id TEXT NOT NULL, owner_uid TEXT NOT NULL,
      storage_path TEXT NOT NULL, mime_type TEXT NOT NULL,
      file_size INTEGER NOT NULL, evidence_mode TEXT NOT NULL,
      started_at TEXT, stopped_at TEXT, uploaded_at TEXT NOT NULL,
      consent_at TEXT NOT NULL, sha256 TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'available',
      FOREIGN KEY (emergency_id) REFERENCES emergencies(id)
    );
    CREATE TABLE emergency_events (
      id TEXT PRIMARY KEY, emergency_id TEXT NOT NULL,
      event_type TEXT NOT NULL, event_at TEXT NOT NULL,
      actor_type TEXT NOT NULL DEFAULT 'system', actor_id TEXT,
      details TEXT NOT NULL DEFAULT '{}',
      FOREIGN KEY (emergency_id) REFERENCES emergencies(id)
    );
    INSERT INTO emergencies(id) VALUES ('emg-1');
    """)


def upload(db_path, evidence_id, barrier, results, max_records=1, size=60):
    conn = sqlite3.connect(db_path, timeout=5, isolation_level=None)
    conn.execute('PRAGMA foreign_keys = ON')
    barrier.wait()
    try:
        conn.execute('BEGIN IMMEDIATE')
        count, total = conn.execute(
            'SELECT COUNT(*), COALESCE(SUM(file_size), 0) '
            'FROM emergency_evidence WHERE emergency_id=?', ('emg-1',)
        ).fetchone()
        if count >= max_records or total + size > 100:
            conn.execute('ROLLBACK')
            results.append('limit_exceeded')
            return
        conn.execute("""INSERT INTO emergency_evidence
          (id, client_evidence_id, emergency_id, owner_uid, storage_path,
           mime_type, file_size, evidence_mode, uploaded_at, consent_at, sha256)
          VALUES (?, ?, 'emg-1', 'uid-1', ?, 'audio/aac', ?, 'audio',
                  '2026-12-21T00:00:00Z', '2026-12-21T00:00:00Z', 'hash')""",
          (evidence_id, evidence_id, f'/private/{evidence_id}', size))
        conn.execute("""INSERT INTO emergency_events
          (id, emergency_id, event_type, event_at, actor_type, actor_id, details)
          VALUES (?, 'emg-1', 'evidence_uploaded', '2026-12-21T00:00:00Z',
                  'citizen', 'uid-1', '{}')""", (f'event-{evidence_id}',))
        conn.execute('COMMIT')
        results.append('created')
    except Exception:
        if conn.in_transaction:
            conn.execute('ROLLBACK')
        raise
    finally:
        conn.close()


def main():
    with tempfile.TemporaryDirectory() as tmp:
        db_path = os.path.join(tmp, 'evidence.sqlite')
        conn = sqlite3.connect(db_path)
        create_schema(conn)
        conn.close()

        barrier = threading.Barrier(2)
        results = []
        threads = [threading.Thread(target=upload, args=(db_path, f'ev-{i}', barrier, results)) for i in range(2)]
        for thread in threads: thread.start()
        for thread in threads: thread.join()

        conn = sqlite3.connect(db_path)
        evidence_count = conn.execute('SELECT COUNT(*) FROM emergency_evidence').fetchone()[0]
        event_count = conn.execute('SELECT COUNT(*) FROM emergency_events').fetchone()[0]
        conn.close()
        assert sorted(results) == ['created', 'limit_exceeded'], results
        assert evidence_count == 1, evidence_count
        assert event_count == 1, event_count

        # Byte quota is checked in the same transaction and leaves no row/event.
        conn = sqlite3.connect(db_path)
        conn.execute('BEGIN IMMEDIATE')
        count, total = conn.execute(
            'SELECT COUNT(*), COALESCE(SUM(file_size), 0) '
            'FROM emergency_evidence WHERE emergency_id=?', ('emg-1',)
        ).fetchone()
        if count >= 10 or total + 50 > 100:
            conn.execute('ROLLBACK')
        else:
            raise AssertionError('Expected byte quota to reject additional evidence')
        assert conn.execute('SELECT COUNT(*) FROM emergency_evidence').fetchone()[0] == 1
        conn.close()

    print('evidence_limits_concurrency_sqlite_test.py: PASS')


if __name__ == '__main__':
    main()
