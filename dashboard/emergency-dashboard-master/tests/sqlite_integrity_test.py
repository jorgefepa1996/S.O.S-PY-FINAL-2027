import sqlite3
con=sqlite3.connect(':memory:')
con.execute('PRAGMA foreign_keys=ON')
con.execute('CREATE TABLE parent(id TEXT PRIMARY KEY)')
con.execute('CREATE TABLE child(id TEXT PRIMARY KEY, parent_id TEXT REFERENCES parent(id))')
con.execute("INSERT INTO parent VALUES ('p1')")
con.execute("INSERT INTO child VALUES ('c1','p1')")
assert con.execute('PRAGMA quick_check').fetchone()[0]=='ok'
assert con.execute('PRAGMA foreign_key_check').fetchall()==[]
con.commit()
con.execute('PRAGMA foreign_keys=OFF')
con.execute("INSERT INTO child VALUES ('c2','missing')")
con.commit()
con.execute('PRAGMA foreign_keys=ON')
assert con.execute('PRAGMA quick_check').fetchone()[0]=='ok'
assert len(con.execute('PRAGMA foreign_key_check').fetchall())==1
print('sqlite_integrity_test.py: PASS')
