import sqlite3, tempfile, os
fd, source = tempfile.mkstemp(suffix='.sqlite'); os.close(fd)
fd, backup = tempfile.mkstemp(suffix='.sqlite'); os.close(fd); os.unlink(backup)
try:
    con = sqlite3.connect(source)
    con.execute('CREATE TABLE emergency(id TEXT PRIMARY KEY, status TEXT)')
    con.execute("INSERT INTO emergency VALUES ('EMG_1','active')")
    con.commit()
    con.execute('VACUUM INTO ?', (backup,))
    con.close()
    restored = sqlite3.connect(backup)
    assert restored.execute('SELECT status FROM emergency WHERE id=?', ('EMG_1',)).fetchone()[0] == 'active'
    restored.close()
    print('backup_sqlite_test.py: PASS')
finally:
    if os.path.exists(source): os.unlink(source)
    if os.path.exists(backup): os.unlink(backup)
