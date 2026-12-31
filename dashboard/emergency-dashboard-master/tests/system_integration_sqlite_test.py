import sqlite3, json

con=sqlite3.connect(':memory:')
con.execute('PRAGMA foreign_keys=ON')
con.executescript('''
CREATE TABLE emergencies(id TEXT PRIMARY KEY, trigger_type TEXT NOT NULL, status TEXT NOT NULL, activated_at TEXT NOT NULL, owner_uid TEXT NOT NULL, latitude REAL, longitude REAL, location_quality TEXT);
CREATE TABLE emergency_events(id TEXT PRIMARY KEY, emergency_id TEXT NOT NULL, event_type TEXT NOT NULL, event_at TEXT NOT NULL, actor_type TEXT NOT NULL, actor_id TEXT, details TEXT, FOREIGN KEY(emergency_id) REFERENCES emergencies(id));
CREATE TABLE police_units(id TEXT PRIMARY KEY, unit_code TEXT UNIQUE NOT NULL, status TEXT NOT NULL, agent_uid TEXT);
CREATE TABLE emergency_unit_assignments(id TEXT PRIMARY KEY, emergency_id TEXT NOT NULL, unit_id TEXT NOT NULL, assigned_by TEXT NOT NULL, assigned_at TEXT NOT NULL, status TEXT NOT NULL, FOREIGN KEY(emergency_id) REFERENCES emergencies(id), FOREIGN KEY(unit_id) REFERENCES police_units(id));
CREATE TABLE emergency_evidence(id TEXT PRIMARY KEY, client_evidence_id TEXT UNIQUE, emergency_id TEXT NOT NULL, owner_uid TEXT NOT NULL, storage_path TEXT NOT NULL, mime_type TEXT NOT NULL, file_size INTEGER NOT NULL, evidence_mode TEXT NOT NULL, uploaded_at TEXT NOT NULL, consent_at TEXT NOT NULL, sha256 TEXT NOT NULL, FOREIGN KEY(emergency_id) REFERENCES emergencies(id));
''')
con.execute("INSERT INTO emergencies VALUES (?,?,?,?,?,?,?,?)",('EMG_1730000000000','panic','active','2026-12-17T10:00:00Z','citizen_uid',-25.3,-57.6,'high'))
con.execute("INSERT INTO police_units VALUES (?,?,?,?)",('unit_1','M-101','available','agent_uid'))
con.execute("INSERT INTO emergency_unit_assignments VALUES (?,?,?,?,?,?)",('assignment_1','EMG_1730000000000','unit_1','operator_1','2026-12-17T10:01:00Z','assigned'))
con.execute("INSERT INTO emergency_events VALUES (?,?,?,?,?,?,?)",('event_1','EMG_1730000000000','emergency_created','2026-12-17T10:00:00Z','citizen','citizen_uid',json.dumps({'status':'active'})))
con.execute("UPDATE emergency_unit_assignments SET status='en_route' WHERE id='assignment_1'")
con.execute("INSERT INTO emergency_events VALUES (?,?,?,?,?,?,?)",('event_2','EMG_1730000000000','police_unit_en_route','2026-12-17T10:02:00Z','police','agent_uid',json.dumps({'unitCode':'M-101','assignmentStatus':'en_route'})))
con.execute("INSERT INTO emergency_evidence VALUES (?,?,?,?,?,?,?,?,?,?,?)",('evd_1','local_1234567890123','EMG_1730000000000','citizen_uid','/private/evd_1.mp4','video/mp4',1234,'video','2026-12-17T10:03:00Z','2026-12-17T10:02:30Z','abc123'))
con.execute("INSERT INTO emergency_events VALUES (?,?,?,?,?,?,?)",('event_3','EMG_1730000000000','evidence_uploaded','2026-12-17T10:03:00Z','citizen','citizen_uid',json.dumps({'evidenceId':'evd_1','evidenceMode':'video','evidenceSizeBytes':1234})))
rows=con.execute('SELECT event_type FROM emergency_events WHERE emergency_id=? ORDER BY event_at ASC',('EMG_1730000000000',)).fetchall()
assert [row[0] for row in rows]==['emergency_created','police_unit_en_route','evidence_uploaded']
assert con.execute("SELECT status FROM emergency_unit_assignments WHERE id='assignment_1'").fetchone()[0]=='en_route'
assert con.execute("SELECT COUNT(*) FROM emergency_evidence WHERE emergency_id='EMG_1730000000000'").fetchone()[0]==1
try:
    con.execute("INSERT INTO emergency_events VALUES ('orphan','missing','bad','now','system',NULL,'{}')")
    raise AssertionError('Foreign key de expediente no aplicada')
except sqlite3.IntegrityError:
    pass
try:
    con.execute("INSERT INTO emergency_evidence VALUES ('evd_2','local_1234567890123','EMG_1730000000000','citizen_uid','/private/other.mp4','video/mp4',1234,'video','now','now','def')")
    raise AssertionError('Idempotency key duplicada aceptada')
except sqlite3.IntegrityError:
    pass
print('system_integration_sqlite_test.py: PASS')
