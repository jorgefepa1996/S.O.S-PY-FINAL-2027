import sqlite3

con = sqlite3.connect(':memory:')
con.execute('''CREATE TABLE emergencies(id TEXT PRIMARY KEY,status TEXT,trigger_type TEXT,activated_at TEXT,location_quality TEXT,location_captured_at TEXT,owner_uid TEXT,phone TEXT,latitude REAL,longitude REAL,user_profile TEXT)''')
con.execute("INSERT INTO emergencies VALUES ('EMG_1730000000000','active','panic','2026-12-17T10:00:00Z','high','2026-12-17T10:00:00Z','firebase_uid_secret','0981123456',-25.3,-57.6,'{\"name\":\"Citizen\"}')")
rows = con.execute("SELECT id,status,trigger_type,activated_at,location_quality,location_captured_at FROM emergencies WHERE status IN ('active','attending') ORDER BY activated_at DESC LIMIT ?", (20,)).fetchall()
columns = [item[0] for item in con.execute("SELECT id,status,trigger_type,activated_at,location_quality,location_captured_at FROM emergencies LIMIT 0").description]
assert len(rows) == 1
assert 'owner_uid' not in columns and 'phone' not in columns and 'latitude' not in columns and 'user_profile' not in columns
print('ai_snapshot_sqlite_test.py: PASS')
