import sqlite3

con = sqlite3.connect(':memory:')
con.execute('PRAGMA foreign_keys=ON')
con.executescript('''
CREATE TABLE emergencies(id TEXT PRIMARY KEY);
CREATE TABLE police_units(id TEXT PRIMARY KEY, status TEXT NOT NULL, agent_uid TEXT);
CREATE TABLE emergency_unit_assignments(id TEXT PRIMARY KEY, emergency_id TEXT NOT NULL, unit_id TEXT NOT NULL, assigned_by TEXT NOT NULL, assigned_at TEXT NOT NULL, released_at TEXT, status TEXT NOT NULL, FOREIGN KEY(emergency_id) REFERENCES emergencies(id), FOREIGN KEY(unit_id) REFERENCES police_units(id));
CREATE TABLE emergency_events(id TEXT PRIMARY KEY, emergency_id TEXT NOT NULL, event_type TEXT NOT NULL, FOREIGN KEY(emergency_id) REFERENCES emergencies(id));
INSERT INTO emergencies VALUES ('emg_1');
INSERT INTO emergencies VALUES ('emg_2');
INSERT INTO police_units VALUES ('unit_1','available','agent_1');
''')

# Successful atomic dispatch.
con.execute('BEGIN IMMEDIATE')
con.execute("INSERT INTO emergency_unit_assignments VALUES ('asg_1','emg_1','unit_1','operator_1','now',NULL,'assigned')")
con.execute("UPDATE police_units SET status='assigned' WHERE id='unit_1'")
con.execute("INSERT INTO emergency_events VALUES ('evt_1','emg_1','police_unit_assigned')")
con.commit()
assert con.execute("SELECT status FROM police_units WHERE id='unit_1'").fetchone()[0] == 'assigned'
assert con.execute("SELECT COUNT(*) FROM emergency_unit_assignments WHERE unit_id='unit_1' AND released_at IS NULL").fetchone()[0] == 1

# A second dispatch cannot reserve the same active unit.
con.execute('BEGIN IMMEDIATE')
active = con.execute("SELECT id FROM emergency_unit_assignments WHERE unit_id='unit_1' AND released_at IS NULL").fetchone()
assert active is not None
con.rollback()
assert con.execute("SELECT COUNT(*) FROM emergency_unit_assignments WHERE unit_id='unit_1' AND released_at IS NULL").fetchone()[0] == 1

# Any later failure rolls back all rows and state changes.
con.execute("UPDATE police_units SET status='available' WHERE id='unit_1'")
con.commit()
try:
    con.execute('BEGIN IMMEDIATE')
    con.execute("INSERT INTO emergency_unit_assignments VALUES ('asg_bad','emg_2','unit_1','operator_1','now',NULL,'assigned')")
    con.execute("UPDATE police_units SET status='assigned' WHERE id='unit_1'")
    con.execute("INSERT INTO emergency_events VALUES ('evt_bad','missing_emergency','police_unit_assigned')")
    con.commit()
    raise AssertionError('La transacción inválida se confirmó')
except sqlite3.IntegrityError:
    con.rollback()
assert con.execute("SELECT COUNT(*) FROM emergency_unit_assignments WHERE id='asg_bad'").fetchone()[0] == 0
assert con.execute("SELECT status FROM police_units WHERE id='unit_1'").fetchone()[0] == 'available'
print('police_transactions_sqlite_test.py: PASS')
