import sqlite3, tempfile, os
fd, source = tempfile.mkstemp(suffix='.sqlite'); os.close(fd)
fd, backup = tempfile.mkstemp(suffix='.sqlite'); os.close(fd); os.unlink(backup)
try:
    con=sqlite3.connect(source)
    con.execute('CREATE TABLE legacy_records(id TEXT PRIMARY KEY, value TEXT)')
    con.execute("INSERT INTO legacy_records VALUES ('old_1','preserve me')")
    con.commit()
    con.execute('VACUUM INTO ?', (backup,))
    con.execute('CREATE TABLE new_migration_marker(id INTEGER PRIMARY KEY)')
    con.commit()
    assert con.execute("SELECT value FROM legacy_records WHERE id='old_1'").fetchone()[0]=='preserve me'
    con.close()
    pre=sqlite3.connect(backup)
    assert pre.execute("SELECT value FROM legacy_records WHERE id='old_1'").fetchone()[0]=='preserve me'
    assert pre.execute("SELECT name FROM sqlite_master WHERE type='table' AND name='new_migration_marker'").fetchone() is None
    pre.close()
    print('migration_backup_sqlite_test.py: PASS')
finally:
    if os.path.exists(source): os.unlink(source)
    if os.path.exists(backup): os.unlink(backup)
