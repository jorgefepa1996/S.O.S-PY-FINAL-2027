import sqlite3

con = sqlite3.connect(':memory:')
con.execute('PRAGMA foreign_keys=ON')
con.execute('CREATE TABLE emergencies (id TEXT PRIMARY KEY)')
con.execute("""CREATE TABLE police_units (
 id TEXT PRIMARY KEY, unit_code TEXT NOT NULL UNIQUE, department TEXT NOT NULL,
 status TEXT NOT NULL DEFAULT 'available', latitude REAL, longitude REAL,
 location_updated_at TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL
)""")
con.execute('ALTER TABLE police_units ADD COLUMN agent_uid TEXT')
con.execute('CREATE UNIQUE INDEX idx_police_units_agent_uid ON police_units(agent_uid) WHERE agent_uid IS NOT NULL')
con.execute("""CREATE TABLE emergency_unit_assignments (
 id TEXT PRIMARY KEY, emergency_id TEXT NOT NULL, unit_id TEXT NOT NULL,
 assigned_by TEXT NOT NULL, assigned_at TEXT NOT NULL, released_at TEXT,
 status TEXT NOT NULL DEFAULT 'assigned',
 FOREIGN KEY (emergency_id) REFERENCES emergencies(id), FOREIGN KEY (unit_id) REFERENCES police_units(id)
)""")
con.execute("""CREATE TABLE police_unit_location_history (
 id TEXT PRIMARY KEY, unit_id TEXT NOT NULL, latitude REAL NOT NULL, longitude REAL NOT NULL,
 accuracy REAL, source TEXT NOT NULL, captured_at TEXT NOT NULL, received_at TEXT NOT NULL,
 FOREIGN KEY (unit_id) REFERENCES police_units(id)
)""")
con.execute("CREATE TABLE emergency_events (id TEXT PRIMARY KEY, emergency_id TEXT NOT NULL, event_type TEXT NOT NULL)")
con.execute("CREATE TABLE police_agent_devices (id TEXT PRIMARY KEY, agent_uid TEXT NOT NULL, unit_id TEXT NOT NULL, fcm_token TEXT NOT NULL UNIQUE, platform TEXT NOT NULL)")
con.execute("INSERT INTO emergencies(id) VALUES ('emg_1')")
con.execute("INSERT INTO police_units(id,unit_code,department,created_at,updated_at,agent_uid) VALUES ('unit_1','M-01','Asuncion','now','now','firebase_uid_1')")
con.execute("INSERT INTO police_agent_devices VALUES ('dev_1','firebase_uid_1','unit_1','fcm_token_test_12345678901234567890','android')")
assert con.execute('SELECT COUNT(*) FROM police_agent_devices d JOIN police_units u ON u.id=d.unit_id AND u.agent_uid=d.agent_uid WHERE d.unit_id=?', ('unit_1',)).fetchone()[0] == 1
con.execute("INSERT INTO emergency_unit_assignments(id,emergency_id,unit_id,assigned_by,assigned_at) VALUES ('asg_1','emg_1','unit_1','op_1','now')")
con.execute("INSERT INTO police_unit_location_history VALUES ('loc_1','unit_1',-25.3,-57.6,8,'gps','now','now')")
try:
    con.execute("INSERT INTO police_units(id,unit_code,department,created_at,updated_at,agent_uid) VALUES ('unit_2','M-02','Asuncion','now','now','firebase_uid_1')")
    raise AssertionError('UID duplicado aceptado')
except sqlite3.IntegrityError:
    pass
assert con.execute('SELECT COUNT(*) FROM police_unit_location_history WHERE unit_id=?', ('unit_1',)).fetchone()[0] == 1
con.execute("INSERT OR IGNORE INTO emergency_events(id,emergency_id,event_type) VALUES ('evt_1','emg_1','ack')")
con.execute("INSERT OR IGNORE INTO emergency_events(id,emergency_id,event_type) VALUES ('evt_1','emg_1','ack')")
assert con.execute('SELECT COUNT(*) FROM emergency_events WHERE id=?', ('evt_1',)).fetchone()[0] == 1
print('police_schema_sqlite_test.py: PASS')
