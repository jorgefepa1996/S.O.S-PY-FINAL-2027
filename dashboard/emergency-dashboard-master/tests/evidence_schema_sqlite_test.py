import sqlite3

con = sqlite3.connect(':memory:')
con.execute('PRAGMA foreign_keys=ON')
con.execute('CREATE TABLE emergencies(id TEXT PRIMARY KEY)')
con.execute('''CREATE TABLE emergency_evidence (
 id TEXT PRIMARY KEY, client_evidence_id TEXT UNIQUE, emergency_id TEXT NOT NULL, owner_uid TEXT NOT NULL,
 storage_path TEXT NOT NULL, mime_type TEXT NOT NULL, file_size INTEGER NOT NULL, evidence_mode TEXT NOT NULL,
 started_at TEXT, stopped_at TEXT, uploaded_at TEXT NOT NULL, consent_at TEXT NOT NULL,
 sha256 TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'available',
 FOREIGN KEY(emergency_id) REFERENCES emergencies(id))''')
con.execute("INSERT INTO emergencies VALUES ('EMG_1730000000000')")
con.execute("INSERT INTO emergency_evidence(id,client_evidence_id,emergency_id,owner_uid,storage_path,mime_type,file_size,evidence_mode,started_at,stopped_at,uploaded_at,consent_at,sha256) VALUES ('evd_1','local_1234567890123','EMG_1730000000000','uid_1','/private/evidence.mp4','video/mp4',1234,'video','2026-12-17T10:00:00Z','2026-12-17T10:01:00Z','2026-12-17T10:02:00Z','2026-12-17T10:02:00Z','abc123')")
assert con.execute("SELECT COUNT(*) FROM emergency_evidence WHERE emergency_id=?", ('EMG_1730000000000',)).fetchone()[0] == 1
try:
    con.execute("INSERT INTO emergency_evidence(id,client_evidence_id,emergency_id,owner_uid,storage_path,mime_type,file_size,evidence_mode,uploaded_at,consent_at,sha256) VALUES ('evd_2','local_1234567890123','EMG_1730000000000','uid_1','/private/other.mp4','video/mp4',1234,'video','now','now','def')")
    raise AssertionError('clientEvidenceId duplicado aceptado')
except sqlite3.IntegrityError:
    pass
try:
    con.execute("INSERT INTO emergency_evidence(id,client_evidence_id,emergency_id,owner_uid,storage_path,mime_type,file_size,evidence_mode,uploaded_at,consent_at,sha256) VALUES ('evd_3','local_9999999999999','missing_emergency','uid_1','/private/other.mp4','video/mp4',1234,'video','now','now','def')")
    raise AssertionError('FK de emergencia inválida aceptada')
except sqlite3.IntegrityError:
    pass
print('evidence_schema_sqlite_test.py: PASS')
