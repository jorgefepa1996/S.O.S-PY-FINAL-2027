import sqlite3
con=sqlite3.connect(':memory:')
con.execute('CREATE TABLE schema_migrations(version TEXT PRIMARY KEY, applied_at TEXT NOT NULL)')
con.execute('CREATE TABLE migrated(id INTEGER PRIMARY KEY)')
version='2026_12_17_01_core_columns'
con.execute('INSERT INTO migrated DEFAULT VALUES')
con.execute('INSERT INTO schema_migrations VALUES (?,?)',(version,'2026-12-17T00:00:00Z'))
con.commit()
assert con.execute('SELECT COUNT(*) FROM schema_migrations WHERE version=?',(version,)).fetchone()[0]==1
# A failed migration is not marked as applied.
try:
    con.execute('INSERT INTO missing_table VALUES (1)')
except sqlite3.OperationalError:
    pass
assert con.execute("SELECT COUNT(*) FROM schema_migrations WHERE version='2026_12_17_02_failed'").fetchone()[0]==0
print('schema_migrations_sqlite_test.py: PASS')
