const sqlite3 = require('./sqlite_driver').verbose();
const path = require('path');
const fs = require('fs');
const { canTransitionAssignment } = require('./police_workflow');
const { ConnectionGate } = require('./database_connection_gate');
const { resolveDatabasePath, prepareDatabaseDirectory } = require('./database_path');

class EmergencyDatabase {
  constructor() {
    this.dbPath = resolveDatabasePath(process.env.SOSPY_DATABASE_PATH, __dirname);
    this.databaseExistedBeforeOpen = fs.existsSync(this.dbPath) && (() => { try { return fs.statSync(this.dbPath).size > 0; } catch (_) { return false; } })();
    this.preMigrationBackupPath = null;
    this.integrityCheckOk = false;
    this.foreignKeyViolations = 0;
    this.db = null;
    // Every statement and full transaction shares one connection gate.
    this.connectionGate = new ConnectionGate();
    this.closing = false;
    this.closePromise = null;
    this.authReady = new Promise((resolve, reject) => { this.resolveAuthReady = resolve; this.rejectAuthReady = reject; });
    this.schemaReady = new Promise((resolve, reject) => { this.resolveSchemaReady = resolve; this.rejectSchemaReady = reject; });
    this.init();
  }

  async createPreMigrationBackup() {
    if (!this.databaseExistedBeforeOpen) return null;
    const backupDirectory = path.resolve(process.env.SOSPY_MIGRATION_BACKUP_DIR || path.join(__dirname, 'private_migration_backups'));
    await fs.promises.mkdir(backupDirectory, { recursive:true, mode:0o700 });
    const directoryStat = await fs.promises.lstat(backupDirectory);
    if (!directoryStat.isDirectory() || directoryStat.isSymbolicLink()) throw new Error('El directorio de respaldo previo a migraciones no es seguro');
    await fs.promises.chmod(backupDirectory, 0o700);
    const filename = `sospy_pre_migration_${new Date().toISOString().replace(/[:.]/g,'-')}.sqlite`;
    const destinationPath = path.join(backupDirectory, filename);
    await new Promise((resolve, reject) => {
      this.db.run('VACUUM INTO ?', [destinationPath], (error) => error ? reject(error) : resolve(true));
    });
    await fs.promises.chmod(destinationPath, 0o600);
    this.preMigrationBackupPath = destinationPath;
    try {
      const names = await fs.promises.readdir(backupDirectory);
      const backups = [];
      for (const name of names) {
        if (!/^sospy_pre_migration_[0-9TZ-]+\.sqlite$/.test(name)) continue;
        const filePath = path.join(backupDirectory, name);
        const stat = await fs.promises.lstat(filePath);
        if (stat.isFile() && !stat.isSymbolicLink()) backups.push({ filePath, mtime:stat.mtimeMs });
      }
      backups.sort((a,b)=>b.mtime-a.mtime);
      for (const oldBackup of backups.slice(10)) await fs.promises.unlink(oldBackup.filePath);
    } catch (retentionError) { console.error('No se pudo aplicar retención de respaldos previos:', retentionError.message); }
    return destinationPath;
  }

  verifyIntegrity() {
    this.integrityCheckOk = false;
    this.foreignKeyViolations = 0;
    return new Promise((resolve, reject) => {
      this.db.all('PRAGMA quick_check', [], (quickError, quickRows) => {
        if (quickError) return reject(quickError);
        const quickOk = Array.isArray(quickRows) && quickRows.length > 0 && quickRows.every(row => Object.values(row)[0] === 'ok');
        if (!quickOk) return reject(new Error('SQLite quick_check detectó una inconsistencia; se bloquea el inicio'));
        this.db.all('PRAGMA foreign_key_check', [], (foreignError, foreignRows) => {
          if (foreignError) return reject(foreignError);
          const violations = Array.isArray(foreignRows) ? foreignRows : [];
          this.foreignKeyViolations = violations.length;
          if (this.foreignKeyViolations > 0) {
            const sample = violations[0];
            const location = sample && sample.table
              ? ` Tabla: ${sample.table}; rowid: ${sample.rowid == null ? 'sin rowid' : sample.rowid}; tabla padre: ${sample.parent || 'desconocida'}.`
              : '';
            const integrityError = new Error(
              `SQLite detectó ${this.foreignKeyViolations} violación(es) de claves foráneas; se bloquea el inicio para evitar operar con datos relacionados inconsistentes.${location} No se modificaron registros automáticamente.`
            );
            integrityError.code = 'SQLITE_FOREIGN_KEY_CHECK_FAILED';
            integrityError.violations = violations;
            console.error('❌', integrityError.message);
            return reject(integrityError);
          }
          this.integrityCheckOk = true;
          resolve({ quickCheck:'ok', foreignKeyViolations:0 });
        });
      });
    });
  }

  createConsistentBackup(destinationPath) {
    return new Promise((resolve, reject) => {
      if (!this.db) return reject(new Error('SQLite no está inicializada'));
      this.db.run('VACUUM INTO ?', [destinationPath], (err) => err ? reject(err) : resolve(true));
    });
  }

  healthCheck() {
    return new Promise((resolve, reject) => {
      if (!this.db) return reject(new Error('SQLite no está inicializada'));
      this.db.get('SELECT 1 AS ok', [], (err, row) => err ? reject(err) : resolve(!!row && row.ok === 1));
    });
  }

  init() {
    try {
      prepareDatabaseDirectory(this.dbPath);
    } catch (pathError) {
      console.error('❌ Ruta SQLite no disponible o insegura:', pathError.message);
      if (this.rejectAuthReady) this.rejectAuthReady(pathError);
      if (this.rejectSchemaReady) this.rejectSchemaReady(pathError);
      return;
    }

    this.db = this.connectionGate.wrap(new sqlite3.Database(this.dbPath, (err) => {
      if (err) {
        console.error('❌ Error conectando a la base de datos:', err.message);
        if (this.rejectAuthReady) this.rejectAuthReady(err);
        if (this.rejectSchemaReady) this.rejectSchemaReady(err);
      } else {
        try {
          fs.chmodSync(this.dbPath, 0o600);
        } catch (permissionError) {
          console.error('❌ No se pudieron restringir los permisos del archivo SQLite:', permissionError.message);
          this.db.close(() => {});
          if (this.rejectAuthReady) this.rejectAuthReady(permissionError);
          if (this.rejectSchemaReady) this.rejectSchemaReady(permissionError);
          return;
        }
        this.db.configure('busyTimeout', 5000);
        this.db.run('PRAGMA foreign_keys = ON', (pragmaError) => {
          if (pragmaError) {
            if (this.rejectAuthReady) this.rejectAuthReady(pragmaError);
            if (this.rejectSchemaReady) this.rejectSchemaReady(pragmaError);
            return;
          }
          console.log('✅ Base de datos SQLite conectada:', this.dbPath);
          this.createPreMigrationBackup()
            .then(() => this.createTables())
            .catch(backupError => {
              console.error('❌ No se pudo crear respaldo previo a migraciones:', backupError.message);
              if (this.rejectAuthReady) this.rejectAuthReady(backupError);
              if (this.rejectSchemaReady) this.rejectSchemaReady(backupError);
            });
        });
      }
    }));
  }

  createTables() {
    const createEmergenciesTable = `
      CREATE TABLE IF NOT EXISTS emergencies (
        id TEXT PRIMARY KEY,
        trigger_type TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'active',
        activated_at TEXT NOT NULL,
        last_location_update TEXT,
        resolved_at TEXT,
        cancelled_at TEXT,
        resolution_notes TEXT,
        cancellation_reason TEXT,
        attended_at TEXT,
        attendance_notes TEXT,
        attending_operator TEXT,
        latitude REAL,
        longitude REAL,
        accuracy REAL,
        location_source TEXT,
        location_captured_at TEXT,
        location_quality TEXT,
        address TEXT,
        user_profile TEXT,
        medical_profile TEXT,
        contacts TEXT,
        owner_uid TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    `;

    const createLocationHistoryTable = `
      CREATE TABLE IF NOT EXISTS location_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        emergency_id TEXT NOT NULL,
        latitude REAL,
        longitude REAL,
        accuracy REAL,
        location_source TEXT,
        location_captured_at TEXT,
        location_quality TEXT,
        address TEXT,
        timestamp TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (emergency_id) REFERENCES emergencies (id)
      )
    `;

    const createNotificationsTable = `
      CREATE TABLE IF NOT EXISTS notifications (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        emergency_id TEXT,
        timestamp TEXT NOT NULL,
        is_read INTEGER DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (emergency_id) REFERENCES emergencies (id)
      )
    `;

    this.db.run(createEmergenciesTable, (err) => {
      if (err) {
        console.error('❌ Error creando tabla emergencias:', err.message);
      } else {
        console.log('✅ Tabla emergencias creada/verificada');
      }
    });

    this.db.run(createLocationHistoryTable, (err) => {
      if (err) {
        console.error('❌ Error creando tabla historial de ubicación:', err.message);
      } else {
        console.log('✅ Tabla historial de ubicación creada/verificada');
      }
    });

    this.db.run(createNotificationsTable, (err) => {
      if (err) {
        console.error('❌ Error creando tabla notificaciones:', err.message);
      } else {
        console.log('✅ Tabla notificaciones creada/verificada');
      }
    });


    this.db.run(`CREATE TABLE IF NOT EXISTS auth_users (
      id TEXT PRIMARY KEY,
      username TEXT NOT NULL COLLATE NOCASE UNIQUE,
      email TEXT NOT NULL DEFAULT '',
      first_name TEXT NOT NULL,
      last_name TEXT NOT NULL,
      role TEXT NOT NULL CHECK(role IN ('admin','supervisor','operator','viewer')),
      password_hash TEXT NOT NULL,
      password_salt TEXT NOT NULL,
      phone TEXT,
      department TEXT,
      is_active INTEGER NOT NULL DEFAULT 1,
      last_login TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )`, (usersTableError) => {
      if (usersTableError) {
        if (this.rejectAuthReady) this.rejectAuthReady(usersTableError);
        if (this.rejectSchemaReady) this.rejectSchemaReady(usersTableError);
        return;
      }
      this.db.run(`CREATE TABLE IF NOT EXISTS auth_audit_logs (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        username TEXT NOT NULL,
        action TEXT NOT NULL,
        resource TEXT NOT NULL,
        details TEXT NOT NULL,
        success INTEGER NOT NULL DEFAULT 1,
        ip_address TEXT,
        created_at TEXT NOT NULL
      )`, (auditTableError) => {
        if (auditTableError) {
          if (this.rejectAuthReady) this.rejectAuthReady(auditTableError);
          if (this.rejectSchemaReady) this.rejectSchemaReady(auditTableError);
          return;
        }
        this.db.run('CREATE INDEX IF NOT EXISTS idx_auth_users_active ON auth_users(is_active)', (usersIndexError) => {
          if (usersIndexError) {
            if (this.rejectAuthReady) this.rejectAuthReady(usersIndexError);
            if (this.rejectSchemaReady) this.rejectSchemaReady(usersIndexError);
            return;
          }
          this.db.run('CREATE INDEX IF NOT EXISTS idx_auth_audit_created ON auth_audit_logs(created_at)', (err) => {
            if (err) {
              if (this.rejectAuthReady) this.rejectAuthReady(err);
              if (this.rejectSchemaReady) this.rejectSchemaReady(err);
            } else {
              this.runStartupMigrations()
                .then(() => {
                  if (this.resolveAuthReady) this.resolveAuthReady();
                  if (this.resolveSchemaReady) this.resolveSchemaReady(true);
                })
                .catch(migrationError => {
                  console.error('Error ejecutando migraciones de inicio:', migrationError.message);
                  if (this.rejectAuthReady) this.rejectAuthReady(migrationError);
                  if (this.rejectSchemaReady) this.rejectSchemaReady(migrationError);
                });
            }
          });
        });
      });
    });;
  }

  ensureSchemaMigrationsTable() {
    return new Promise((resolve, reject) => {
      this.db.run(`CREATE TABLE IF NOT EXISTS schema_migrations (
        version TEXT PRIMARY KEY,
        applied_at TEXT NOT NULL
      )`, (error) => error ? reject(error) : resolve(true));
    });
  }

  runMigration(version, migration) {
    return new Promise((resolve, reject) => {
      this.db.get('SELECT version FROM schema_migrations WHERE version=?', [version], async (lookupError, row) => {
        if (lookupError) return reject(lookupError);
        if (row) return resolve(false);
        try {
          await migration();
          this.db.run('INSERT INTO schema_migrations (version, applied_at) VALUES (?, ?)', [version, new Date().toISOString()], (insertError) => insertError ? reject(insertError) : resolve(true));
        } catch (migrationError) { reject(migrationError); }
      });
    });
  }

  runStartupMigrations() {
    return this.ensureSchemaMigrationsTable()
      .then(() => this.runMigration('2026_12_17_01_core_columns', () => this.addMissingColumns().then(() => this.ensureOwnerUidColumn()).then(() => this.ensureLocationMetadataColumns())))
      .then(() => this.runMigration('2026_12_17_02_emergency_events', () => this.ensureEmergencyEventsTable()))
      .then(() => this.runMigration('2026_12_17_03_police_units', () => this.ensurePoliceTables()))
      .then(() => this.runMigration('2026_12_17_04_evidence', () => this.ensureEmergencyEvidenceTable()))
      .then(() => this.verifyIntegrity());
  }

  // Migraciones secuenciales de columnas históricas antes de aceptar tráfico.
  ensureColumns(table, columns) {
    return new Promise((resolve, reject) => {
      this.db.all(`PRAGMA table_info(${table})`, [], (err, rows) => {
        if (err) return reject(err);
        const existing = new Set((rows || []).map(row => row.name));
        const missing = columns.filter(column => !existing.has(column.name));
        const addNext = (index) => {
          if (index >= missing.length) return resolve(true);
          const column = missing[index];
          this.db.run(`ALTER TABLE ${table} ADD COLUMN ${column.name} ${column.type}`, (alterError) => {
            if (alterError && !/duplicate column name/i.test(alterError.message || '')) return reject(alterError);
            addNext(index + 1);
          });
        };
        addNext(0);
      });
    });
  }

  addMissingColumns() {
    return this.ensureColumns('emergencies', [
      { name:'attended_at', type:'TEXT' },
      { name:'attendance_notes', type:'TEXT' },
      { name:'attending_operator', type:'TEXT' },
      { name:'medical_profile', type:'TEXT' },
      { name:'comments', type:'TEXT' }
    ]).then(() => this.ensureColumns('notifications', [
      { name:'emergency_id', type:'TEXT' },
      { name:'is_read', type:'INTEGER DEFAULT 0' }
    ]));
  }

  // Asegurar la columna de propiedad antes de insertar (también en DB antiguas).
  ensureOwnerUidColumn() {
    return new Promise((resolve, reject) => {
      this.db.all('PRAGMA table_info(emergencies)', (err, rows) => {
        if (err) return reject(err);
        const exists = (rows || []).some(row => row.name === 'owner_uid');
        if (exists) return resolve();
        this.db.run('ALTER TABLE emergencies ADD COLUMN owner_uid TEXT', (alterError) => {
          if (alterError && !/duplicate column name/i.test(alterError.message || '')) return reject(alterError);
          resolve();
        });
      });
    });
  }

  // Asegurar metadatos de calidad de ubicación en bases nuevas y antiguas.
  ensureLocationMetadataColumns() {
    const ensure = (table) => new Promise((resolve, reject) => {
      this.db.all(`PRAGMA table_info(${table})`, (err, rows) => {
        if (err) return reject(err);
        const existing = new Set((rows || []).map(row => row.name));
        const columns = [
          ['location_source', 'TEXT'],
          ['location_captured_at', 'TEXT'],
          ['location_quality', 'TEXT']
        ];
        const missing = columns.filter(([name]) => !existing.has(name));
        const addNext = (index) => {
          if (index >= missing.length) return resolve();
          const [name, type] = missing[index];
          this.db.run(`ALTER TABLE ${table} ADD COLUMN ${name} ${type}`, (alterError) => {
            if (alterError && !/duplicate column name/i.test(alterError.message || '')) return reject(alterError);
            addNext(index + 1);
          });
        };
        addNext(0);
      });
    });
    return ensure('emergencies').then(() => ensure('location_history'));
  }

  // Expediente cronológico: eventos mínimos, sin copiar datos personales ni evidencias.
  ensureEmergencyEventsTable() {
    return new Promise((resolve, reject) => {
      this.db.run(`CREATE TABLE IF NOT EXISTS emergency_events (
        id TEXT PRIMARY KEY,
        emergency_id TEXT NOT NULL,
        event_type TEXT NOT NULL,
        event_at TEXT NOT NULL,
        actor_type TEXT NOT NULL DEFAULT 'system',
        actor_id TEXT,
        details TEXT NOT NULL DEFAULT '{}',
        FOREIGN KEY (emergency_id) REFERENCES emergencies(id)
      )`, (err) => {
        if (err) return reject(err);
        this.db.run('CREATE INDEX IF NOT EXISTS idx_emergency_events_timeline ON emergency_events(emergency_id, event_at)', (indexErr) => indexErr ? reject(indexErr) : resolve(true));
      });
    });
  }

  hasEmergencyEvent(eventId) {
    if (typeof eventId !== 'string' || !eventId.trim()) return Promise.resolve(false);
    return this.ensureEmergencyEventsTable().then(() => new Promise((resolve, reject) => {
      this.db.get('SELECT 1 AS found FROM emergency_events WHERE id = ? LIMIT 1', [eventId], (error, row) => {
        if (error) return reject(error);
        resolve(!!row);
      });
    }));
  }

  recordEmergencyEvent(event) {
    return this.ensureEmergencyEventsTable().then(() => new Promise((resolve, reject) => {
      const safeDetails = event.details && typeof event.details === 'object' ? event.details : {};
      const allowed = {};
      ['status', 'triggerType', 'locationQuality', 'locationSource', 'accuracyMeters', 'notesCode', 'unitCode', 'assignmentStatus', 'evidenceId', 'evidenceMode', 'evidenceSizeBytes'].forEach((key) => {
        if (safeDetails[key] !== undefined && safeDetails[key] !== null) allowed[key] = safeDetails[key];
      });
      const id = event.id || `evt_${require('crypto').randomUUID()}`;
      this.db.run(`INSERT OR IGNORE INTO emergency_events (id, emergency_id, event_type, event_at, actor_type, actor_id, details)
        VALUES (?, ?, ?, ?, ?, ?, ?)`, [id, event.emergencyId, event.type, event.at || new Date().toISOString(), event.actorType || 'system', event.actorId || null, JSON.stringify(allowed)], (err) => err ? reject(err) : resolve(id));
    }));
  }

  getEmergencyEvents(emergencyId, limit = 500) {
    return this.ensureEmergencyEventsTable().then(() => new Promise((resolve, reject) => {
      const boundedLimit = Math.max(1, Math.min(Number(limit) || 500, 1000));
      this.db.all('SELECT id, emergency_id, event_type, event_at, actor_type, actor_id, details FROM emergency_events WHERE emergency_id = ? ORDER BY event_at ASC, rowid ASC LIMIT ?', [emergencyId, boundedLimit], (err, rows) => {
        if (err) return reject(err);
        resolve((rows || []).map(row => ({ ...row, details: JSON.parse(row.details || '{}') })));
      });
    }));
  }

  // Registro institucional de móviles y asignaciones de respuesta.
  ensurePoliceTables() {
    return new Promise((resolve, reject) => {
      this.db.run(`CREATE TABLE IF NOT EXISTS police_units (
        id TEXT PRIMARY KEY, unit_code TEXT NOT NULL UNIQUE, department TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'available' CHECK(status IN ('available','assigned','en_route','on_scene','out_of_service')),
        latitude REAL, longitude REAL, location_updated_at TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL
      )`, (err) => {
        if (err) return reject(err);
        this.db.run(`CREATE TABLE IF NOT EXISTS emergency_unit_assignments (
          id TEXT PRIMARY KEY, emergency_id TEXT NOT NULL, unit_id TEXT NOT NULL,
          assigned_by TEXT NOT NULL, assigned_at TEXT NOT NULL, released_at TEXT,
          status TEXT NOT NULL DEFAULT 'assigned' CHECK(status IN ('assigned','en_route','on_scene','completed','cancelled')),
          FOREIGN KEY (emergency_id) REFERENCES emergencies(id), FOREIGN KEY (unit_id) REFERENCES police_units(id)
        )`, (assignmentErr) => {
          if (assignmentErr) return reject(assignmentErr);
          this.db.all('PRAGMA table_info(police_units)', [], (pragmaErr, columns) => {
            if (pragmaErr) return reject(pragmaErr);
            const hasAgentUid = (columns || []).some(column => column.name === 'agent_uid');
            const ensureAgent = (done) => hasAgentUid ? done() : this.db.run('ALTER TABLE police_units ADD COLUMN agent_uid TEXT', done);
            ensureAgent((alterErr) => {
              if (alterErr) return reject(alterErr);
              this.db.run('CREATE UNIQUE INDEX IF NOT EXISTS idx_police_units_agent_uid ON police_units(agent_uid) WHERE agent_uid IS NOT NULL', (uniqueErr) => {
                if (uniqueErr) return reject(uniqueErr);
                this.db.run('CREATE INDEX IF NOT EXISTS idx_unit_assignments_emergency ON emergency_unit_assignments(emergency_id, assigned_at)', (indexErr) => {
                  if (indexErr) return reject(indexErr);
                  this.db.run(`CREATE TABLE IF NOT EXISTS police_unit_location_history (
                    id TEXT PRIMARY KEY, unit_id TEXT NOT NULL, latitude REAL NOT NULL, longitude REAL NOT NULL,
                    accuracy REAL, source TEXT NOT NULL, captured_at TEXT NOT NULL, received_at TEXT NOT NULL,
                    FOREIGN KEY (unit_id) REFERENCES police_units(id)
                  )`, (historyErr) => {
                    if (historyErr) return reject(historyErr);
                    this.db.run('CREATE INDEX IF NOT EXISTS idx_police_location_history_unit_time ON police_unit_location_history(unit_id, captured_at)', (historyIndexErr) => {
                      if (historyIndexErr) return reject(historyIndexErr);
                      this.db.run(`CREATE TABLE IF NOT EXISTS police_agent_devices (
                        id TEXT PRIMARY KEY, agent_uid TEXT NOT NULL, unit_id TEXT NOT NULL, fcm_token TEXT NOT NULL UNIQUE,
                        platform TEXT NOT NULL, created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
                        FOREIGN KEY (unit_id) REFERENCES police_units(id)
                      )`, (deviceErr) => {
                        if (deviceErr) return reject(deviceErr);
                        this.db.run('CREATE INDEX IF NOT EXISTS idx_police_agent_devices_unit ON police_agent_devices(unit_id, agent_uid)', (deviceIndexErr) => deviceIndexErr ? reject(deviceIndexErr) : resolve(true));
                      });
                    });
                  });
                });
              });
            });
          });
        });
      });
    });
  }

  bindPoliceAgent(unitId, agentUid) {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      this.db.run('UPDATE police_units SET agent_uid=?, updated_at=? WHERE id=?', [agentUid, new Date().toISOString(), unitId], function(err) {
        if (err) return reject(err);
        if (!this.changes) return resolve(null);
        resolve({ id: unitId, agentUid });
      });
    })).then(async result => {
      if (!result) return null;
      const unit = await this.getPoliceUnitForAgent(agentUid);
      return unit ? { id: unit.id, unitCode: unit.unit_code, department: unit.department, agentUid } : result;
    });
  }

  getPoliceUnitById(unitId) {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      this.db.get('SELECT id, unit_code, department, status, agent_uid FROM police_units WHERE id=?', [unitId], (err, row) => err ? reject(err) : resolve(row || null));
    }));
  }

  getPoliceUnitForAgent(agentUid) {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      this.db.get('SELECT id, unit_code, department, status, agent_uid FROM police_units WHERE agent_uid=?', [agentUid], (err, row) => err ? reject(err) : resolve(row || null));
    }));
  }

  getPoliceAssignmentsForUnit(unitId) {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      this.db.all(`SELECT a.id, a.emergency_id, a.assigned_at, a.status, e.activated_at, e.trigger_type, e.status AS emergency_status,
        e.latitude, e.longitude, e.accuracy, e.address, e.location_quality, e.location_captured_at
        FROM emergency_unit_assignments a JOIN emergencies e ON e.id=a.emergency_id
        WHERE a.unit_id=? AND a.released_at IS NULL ORDER BY a.assigned_at ASC`, [unitId], (err, rows) => {
          if (err) return reject(err);
          const assignments = (rows || []).map(row => {
            let address = null;
            try { address = row.address ? JSON.parse(row.address) : null; } catch (_) {}
            return { ...row, address };
          });
          resolve(assignments);
        });
    }));
  }

  getPoliceAssignmentForUnit(assignmentId, unitId) {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      this.db.get('SELECT id, emergency_id, status, released_at FROM emergency_unit_assignments WHERE id=? AND unit_id=?', [assignmentId, unitId], (err, row) => err ? reject(err) : resolve(row || null));
    }));
  }

  updatePoliceUnitLocation(unitId, location) {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      const capturedAt = location.capturedAt || new Date().toISOString();
      const receivedAt = new Date().toISOString();
      this.db.run('UPDATE police_units SET latitude=?, longitude=?, location_updated_at=?, updated_at=? WHERE id=?', [location.latitude, location.longitude, capturedAt, receivedAt, unitId], (err) => {
        if (err) return reject(err);
        this.db.run(`INSERT INTO police_unit_location_history (id, unit_id, latitude, longitude, accuracy, source, captured_at, received_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`, [`ploc_${require('crypto').randomUUID()}`, unitId, location.latitude, location.longitude, location.accuracy, location.source || 'unknown', capturedAt, receivedAt], (historyErr) => {
          if (historyErr) return reject(historyErr);
          this.db.run(`DELETE FROM police_unit_location_history WHERE unit_id=? AND id NOT IN (SELECT id FROM police_unit_location_history WHERE unit_id=? ORDER BY captured_at DESC LIMIT 10000)`, [unitId, unitId], (cleanupErr) => cleanupErr ? reject(cleanupErr) : resolve({ location_updated_at: capturedAt }));
        });
      });
    }));
  }

  savePoliceAgentDevice(agentUid, unitId, fcmToken, platform) {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      const now = new Date().toISOString();
      this.db.run(`INSERT INTO police_agent_devices (id, agent_uid, unit_id, fcm_token, platform, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?) ON CONFLICT(fcm_token) DO UPDATE SET agent_uid=excluded.agent_uid, unit_id=excluded.unit_id, platform=excluded.platform, updated_at=excluded.updated_at`,
        [`pdev_${require('crypto').randomUUID()}`, agentUid, unitId, fcmToken, platform, now, now], (err) => err ? reject(err) : resolve(true));
    }));
  }

  getPoliceAgentDeviceTokensForUnit(unitId) {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      this.db.all(`SELECT d.fcm_token FROM police_agent_devices d JOIN police_units u ON u.id=d.unit_id AND u.agent_uid=d.agent_uid
        WHERE d.unit_id=?`, [unitId], (err, rows) => err ? reject(err) : resolve((rows || []).map(row => row.fcm_token)));
    }));
  }

  deletePoliceAgentDeviceToken(fcmToken) {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      this.db.run('DELETE FROM police_agent_devices WHERE fcm_token=?', [fcmToken], function(err) { err ? reject(err) : resolve(this.changes > 0); });
    }));
  }

  getPoliceUnitLocationHistory(unitId, limit = 100) {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      const boundedLimit = Math.max(1, Math.min(Number(limit) || 100, 500));
      this.db.all('SELECT latitude, longitude, accuracy, source, captured_at, received_at FROM police_unit_location_history WHERE unit_id=? ORDER BY captured_at DESC LIMIT ?', [unitId, boundedLimit], (err, rows) => err ? reject(err) : resolve(rows || []));
    }));
  }

  listPoliceUnits() {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      this.db.all(`SELECT u.id, u.unit_code, u.department, u.status, u.latitude, u.longitude, u.location_updated_at, u.updated_at, lh.accuracy AS location_accuracy, lh.source AS location_source, CASE WHEN u.agent_uid IS NOT NULL THEN 1 ELSE 0 END AS agent_assigned FROM police_units u LEFT JOIN police_unit_location_history lh ON lh.id=(SELECT h.id FROM police_unit_location_history h WHERE h.unit_id=u.id ORDER BY h.captured_at DESC, h.received_at DESC LIMIT 1) ORDER BY u.unit_code`, [], (err, rows) => err ? reject(err) : resolve(rows || []));
    }));
  }

  savePoliceUnit(unit) {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      const now = new Date().toISOString();
      this.db.run(`INSERT INTO police_units (id, unit_code, department, status, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?) ON CONFLICT(id) DO UPDATE SET department=excluded.department, updated_at=excluded.updated_at`,
        [unit.id, unit.unitCode, unit.department, unit.status || 'available', now, now], function(err) {
          if (err) return reject(err);
          resolve({ id: unit.id, unitCode: unit.unitCode, department: unit.department, status: unit.status || 'available' });
        });
    }));
  }

  // Ejecutar una transacción completa sin solaparla con otra en esta conexión.
  _runSerializedTransaction(execute) {
    if (this.closing) return Promise.reject(new Error('La conexión SQLite se está cerrando o ya fue cerrada'));
    return this.connectionGate.transaction(execute);
  }

  assignPoliceUnit(emergencyId, unitId, actorId) {
    return this.ensurePoliceTables().then(() => this.ensureEmergencyEventsTable()).then(() => this._runSerializedTransaction(() => new Promise((resolve, reject) => {
      const self = this;
      const now = new Date().toISOString();
      const rollbackResult = (result) => self.db.run('ROLLBACK', () => resolve(result));
      const rollbackError = (error) => self.db.run('ROLLBACK', () => reject(error));
      self.db.run('BEGIN IMMEDIATE', (beginErr) => {
        if (beginErr) return reject(beginErr);
        self.db.get('SELECT id, unit_code, department, status, agent_uid FROM police_units WHERE id=?', [unitId], (unitErr, unit) => {
          if (unitErr) return rollbackError(unitErr);
          if (!unit) return rollbackResult(null);
          self.db.get('SELECT id, emergency_id FROM emergency_unit_assignments WHERE unit_id=? AND released_at IS NULL', [unitId], (assignmentErr, existing) => {
            if (assignmentErr) return rollbackError(assignmentErr);
            if (existing && existing.emergency_id === emergencyId) return rollbackResult({ ...unit, assignmentId: existing.id, alreadyAssigned: true });
            if (unit.status === 'out_of_service') return rollbackResult({ unavailable: true, busy: false });
            if (!unit.agent_uid) return rollbackResult({ unavailable: true, unstaffed: true });
            if (existing || unit.status !== 'available') return rollbackResult({ unavailable: true, busy: true });
            const assignmentId = `asg_${require('crypto').randomUUID()}`;
            self.db.run(`INSERT INTO emergency_unit_assignments (id, emergency_id, unit_id, assigned_by, assigned_at, status) VALUES (?, ?, ?, ?, ?, 'assigned')`, [assignmentId, emergencyId, unitId, actorId, now], (insertErr) => {
              if (insertErr) return rollbackError(insertErr);
              self.db.run(`UPDATE police_units SET status='assigned', updated_at=? WHERE id=?`, [now, unitId], function(updateErr) {
                if (updateErr) return rollbackError(updateErr);
                if (!this.changes) return rollbackError(new Error('No se pudo reservar el móvil'));
                const eventId = `evt_${require('crypto').randomUUID()}`;
                const details = JSON.stringify({ unitCode: unit.unit_code, status: 'assigned' });
                self.db.run(`INSERT INTO emergency_events (id, emergency_id, event_type, event_at, actor_type, actor_id, details) VALUES (?, ?, 'police_unit_assigned', ?, 'institutional_user', ?, ?)`, [eventId, emergencyId, now, actorId, details], (eventErr) => {
                  if (eventErr) return rollbackError(eventErr);
                  self.db.run('COMMIT', (commitErr) => {
                    if (commitErr) return rollbackError(commitErr);
                    resolve({ ...unit, assignmentId, assignedAt: now, status: 'assigned' });
                  });
                });
              });
            });
          });
        });
      });
    })));
  }

  transitionPoliceAssignment(assignmentId, unitId, status, actorId, clientEventId) {
    const eventTypes = { en_route: 'police_unit_en_route', on_scene: 'police_unit_on_scene' };
    if (!eventTypes[status]) return Promise.reject(new Error('Estado policial inválido'));
    return this.ensurePoliceTables().then(() => this.ensureEmergencyEventsTable()).then(() => this._runSerializedTransaction(() => new Promise((resolve, reject) => {
      const self = this;
      const now = new Date().toISOString();
      const rollbackResult = (result) => self.db.run('ROLLBACK', () => resolve(result));
      const rollbackError = (error) => self.db.run('ROLLBACK', () => reject(error));
      self.db.run('BEGIN IMMEDIATE', (beginErr) => {
        if (beginErr) return reject(beginErr);
        self.db.get(`SELECT a.id, a.emergency_id, a.status, a.released_at, u.unit_code
          FROM emergency_unit_assignments a JOIN police_units u ON u.id=a.unit_id
          WHERE a.id=? AND a.unit_id=?`, [assignmentId, unitId], (lookupErr, assignment) => {
          if (lookupErr) return rollbackError(lookupErr);
          if (!assignment || assignment.released_at) return rollbackResult({ notFound: true });
          if (!canTransitionAssignment(assignment.status, status)) return rollbackResult({ invalidTransition: true, currentStatus: assignment.status });
          self.db.run('UPDATE emergency_unit_assignments SET status=? WHERE id=? AND released_at IS NULL', [status, assignmentId], (assignmentUpdateErr) => {
            if (assignmentUpdateErr) return rollbackError(assignmentUpdateErr);
            self.db.run('UPDATE police_units SET status=?, updated_at=? WHERE id=?', [status, now, unitId], (unitUpdateErr) => {
              if (unitUpdateErr) return rollbackError(unitUpdateErr);
              const eventId = clientEventId ? `police_status_${clientEventId}` : `evt_${require('crypto').randomUUID()}`;
              const details = JSON.stringify({ unitCode: assignment.unit_code, assignmentStatus: status });
              self.db.run(`INSERT OR IGNORE INTO emergency_events (id, emergency_id, event_type, event_at, actor_type, actor_id, details) VALUES (?, ?, ?, ?, 'police_agent', ?, ?)`, [eventId, assignment.emergency_id, eventTypes[status], now, actorId, details], (eventErr) => {
                if (eventErr) return rollbackError(eventErr);
                self.db.run('COMMIT', (commitErr) => {
                  if (commitErr) return rollbackError(commitErr);
                  resolve({ success: true, status, updatedAt: now, unitCode: assignment.unit_code, emergencyId: assignment.emergency_id });
                });
              });
            });
          });
        });
      });
    })));
  }

  updatePoliceUnitStatus(unitId, status, actorId) {
    const allowed = ['available','assigned','en_route','on_scene','out_of_service'];
    if (!allowed.includes(status)) return Promise.reject(new Error('Estado de móvil inválido'));
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      const now = new Date().toISOString();
      this.db.get('SELECT id, unit_code FROM police_units WHERE id=?', [unitId], (lookupErr, unit) => {
        if (lookupErr) return reject(lookupErr);
        if (!unit) return resolve(null);
        this.db.run('UPDATE police_units SET status=?, updated_at=? WHERE id=?', [status, now, unitId], async function(updateErr) {
          if (updateErr) return reject(updateErr);
          try {
            const eventType = status === 'en_route' ? 'police_unit_en_route' : status === 'on_scene' ? 'police_unit_on_scene' : status === 'available' ? 'police_unit_available' : status === 'out_of_service' ? 'police_unit_out_of_service' : 'police_unit_status_changed';
            resolve({ id: unit.id, unitCode: unit.unit_code, status, updatedAt: now, eventType, actorId });
          } catch (e) { reject(e); }
        });
      });
    }));
  }

  getActiveAssignmentsForUnit(unitId) {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      this.db.all(`SELECT id, emergency_id, status FROM emergency_unit_assignments WHERE unit_id=? AND released_at IS NULL`, [unitId], (err, rows) => err ? reject(err) : resolve(rows || []));
    }));
  }

  updatePoliceAssignmentStatus(assignmentId, status, at = new Date().toISOString()) {
    const terminal = ['completed','cancelled'].includes(status);
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      const sql = terminal
        ? 'UPDATE emergency_unit_assignments SET status=?, released_at=? WHERE id=? AND released_at IS NULL'
        : 'UPDATE emergency_unit_assignments SET status=? WHERE id=? AND released_at IS NULL';
      const params = terminal ? [status, at, assignmentId] : [status, assignmentId];
      this.db.run(sql, params, function(err) { if (err) return reject(err); resolve(this.changes > 0); });
    }));
  }

  getEmergencyUnitAssignments(emergencyId) {
    return this.ensurePoliceTables().then(() => new Promise((resolve, reject) => {
      this.db.all(`SELECT a.id, a.emergency_id, a.assigned_at, a.released_at, a.status, u.unit_code, u.department
        FROM emergency_unit_assignments a JOIN police_units u ON u.id=a.unit_id
        WHERE a.emergency_id=? ORDER BY a.assigned_at ASC`, [emergencyId], (err, rows) => err ? reject(err) : resolve(rows || []));
    }));
  }

  // Crear nueva emergencia
  createEmergency(emergency) {
    return this.ensureOwnerUidColumn().then(() => this.ensureLocationMetadataColumns())
      .then(() => this.ensureEmergencyEventsTable())
      .then(() => this._runSerializedTransaction(async () => {
        const sql = `
          INSERT INTO emergencies (
            id, trigger_type, status, activated_at, latitude, longitude,
            accuracy, location_source, location_captured_at, location_quality, address, user_profile, medical_profile, contacts, comments, owner_uid
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
          ON CONFLICT(id) DO NOTHING
        `;

        const params = [
          emergency.id,
          emergency.triggerType,
          emergency.status,
          emergency.activatedAt,
          emergency.location?.latitude,
          emergency.location?.longitude,
          emergency.location?.accuracy,
          emergency.location?.source || null,
          emergency.location?.capturedAt || null,
          emergency.location?.quality || null,
          JSON.stringify(emergency.location?.address),
          JSON.stringify(emergency.userProfile),
          JSON.stringify(emergency.medicalProfile),
          JSON.stringify(emergency.contacts),
          JSON.stringify(emergency.comments || []),
          emergency.ownerUid || null
        ];
        const run = (statement, args = []) => new Promise((resolve, reject) => {
          this.db.run(statement, args, function (error) {
            if (error) reject(error);
            else resolve(this.changes);
          });
        });
        await run('BEGIN IMMEDIATE');
        try {
          const changes = await run(sql, params);
          if (changes > 0) {
            const details = JSON.stringify({
              status: emergency.status, triggerType: emergency.triggerType,
              locationQuality: emergency.location?.quality || 'unknown',
              locationSource: emergency.location?.source || 'unknown',
              accuracyMeters: emergency.location?.accuracy ?? null
            });
            const eventRows = await run(
              `INSERT INTO emergency_events (id, emergency_id, event_type, event_at, actor_type, actor_id, details)
                VALUES (?, ?, 'emergency_created', ?, 'citizen', ?, ?)`,
              [`evt_${require('crypto').randomUUID()}`, emergency.id, emergency.activatedAt, emergency.ownerUid || null, details]
            );
            if (eventRows !== 1) throw new Error('No se pudo persistir el evento inicial del SOS');
          }
          // An acknowledgement is returned only after both rows are durable.
          await run('COMMIT');
          if (changes > 0) console.log('✅ Emergencia y evento inicial guardados:', emergency.id);
          return changes;
        } catch (error) {
          try { await run('ROLLBACK'); }
          catch (rollbackError) {
            const failure = new AggregateError([error, rollbackError], 'No se pudo revertir la transacción SOS');
            this.connectionGate.stop(failure);
            throw failure;
          }
          throw error;
        }
      }));
  }

  // Actualizar emergencia
  updateEmergency(emergency) {
    const self = this;
    return this.ensureLocationMetadataColumns().then(() => new Promise((resolve, reject) => {
      const sql = `
        UPDATE emergencies SET
          status = ?,
          last_location_update = ?,
          resolved_at = ?,
          cancelled_at = ?,
          resolution_notes = ?,
          cancellation_reason = ?,
          attended_at = ?,
          attendance_notes = ?,
          attending_operator = ?,
          latitude = ?,
          longitude = ?,
          accuracy = ?,
          location_source = ?,
          location_captured_at = ?,
          location_quality = ?,
          address = ?,
          comments = ?,
          updated_at = CURRENT_TIMESTAMP
        WHERE id = ?
      `;

      const params = [
        emergency.status,
        emergency.lastLocationUpdate,
        emergency.resolvedAt,
        emergency.cancelledAt,
        emergency.resolutionNotes,
        emergency.cancellationReason,
        emergency.attendingAt,
        emergency.attendanceNotes,
        emergency.assignedOperator,
        emergency.location?.latitude,
        emergency.location?.longitude,
        emergency.location?.accuracy,
        emergency.location?.source || null,
        emergency.location?.capturedAt || null,
        emergency.location?.quality || null,
        JSON.stringify(emergency.location?.address),
        JSON.stringify(emergency.comments || []),
        emergency.id
      ];

      this.db.run(sql, params, function (err) {
        if (err) {
          console.error('❌ Error actualizando emergencia:', err.message);
          reject(err);
        } else {
          const changes = this.changes;
          console.log('✅ Emergencia actualizada en BD:', emergency.id);
          resolve(changes);
        }
      });
    }));
  }

  // Obtener todas las emergencias activas
  getActiveEmergencies() {
    return new Promise((resolve, reject) => {
      const sql = `
        SELECT * FROM emergencies 
        WHERE status = 'active' 
        ORDER BY activated_at DESC
      `;

      this.db.all(sql, [], (err, rows) => {
        if (err) {
          console.error('❌ Error obteniendo emergencias activas:', err.message);
          reject(err);
        } else {
          const emergencies = rows.map(row => this.parseEmergencyFromDB(row));
          console.log('✅ Emergencias activas cargadas de BD:', emergencies.length);
          resolve(emergencies);
        }
      });
    });
  }

  // Obtener todas las emergencias (para historial)
  getAllEmergencies() {
    return new Promise((resolve, reject) => {
      const sql = `
        SELECT * FROM emergencies 
        ORDER BY activated_at DESC
      `;

      this.db.all(sql, [], (err, rows) => {
        if (err) {
          console.error('❌ Error obteniendo todas las emergencias:', err.message);
          reject(err);
        } else {
          const emergencies = rows.map(row => this.parseEmergencyFromDB(row));
          console.log('✅ Todas las emergencias cargadas de BD:', emergencies.length);
          resolve(emergencies);
        }
      });
    });
  }

  // Obtener emergencia por ID
  getEmergencyById(id) {
    return new Promise((resolve, reject) => {
      const sql = 'SELECT * FROM emergencies WHERE id = ?';

      this.db.get(sql, [id], (err, row) => {
        if (err) {
          console.error('❌ Error obteniendo emergencia:', err.message);
          reject(err);
        } else {
          const emergency = row ? this.parseEmergencyFromDB(row) : null;
          resolve(emergency);
        }
      });
    });
  }

  // Guardar historial de ubicación
  saveLocationHistory(emergencyId, location) {
    const self = this;
    return this.ensureLocationMetadataColumns().then(() => new Promise((resolve, reject) => {
      const sql = `
        INSERT INTO location_history (
          emergency_id, latitude, longitude, accuracy, location_source, location_captured_at, location_quality, address
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
      `;

      const params = [
        emergencyId,
        location.latitude,
        location.longitude,
        location.accuracy,
        location.source || null,
        location.capturedAt || null,
        location.quality || null,
        JSON.stringify(location.address)
      ];

      this.db.run(sql, params, function (err) {
        if (err) {
          console.error('❌ Error guardando historial de ubicación:', err.message);
          reject(err);
        } else {
          const historyId = this.lastID;
          self.recordEmergencyEvent({ emergencyId, type: 'location_recorded', at: location.capturedAt || new Date().toISOString(), actorType: 'citizen', details: { locationQuality: location.quality || 'unknown', locationSource: location.source || 'unknown', accuracyMeters: location.accuracy ?? null } })
            .then(() => { console.log('✅ Ubicación y evento cronológico guardados'); resolve(historyId); })
            .catch(reject);
        }
      });
    }));
  }

  // =============================================
  // MÉTODOS DE NOTIFICACIONES
  // =============================================

  // Guardar nueva notificación
  createNotification(notification) {
    return new Promise((resolve, reject) => {
      const id = notification.id || Math.random().toString(36).substr(2, 9);
      const sql = `
        INSERT INTO notifications (
          id, type, title, message, emergency_id, timestamp
        ) VALUES (?, ?, ?, ?, ?, ?)
      `;

      const params = [
        id,
        notification.type,
        notification.title,
        notification.message,
        notification.emergency_id || notification.emergency?.id || null,
        notification.timestamp || new Date().toISOString()
      ];

      this.db.run(sql, params, function (err) {
        if (err) {
          console.error('❌ Error guardando notificación en DB:', err.message);
          console.error('Data intentada:', { id, type: notification.type, emergency_id: params[4] });
          reject(err);
        } else {
          console.log(`✅ Notificación persistida exitosamente: ${id} (${notification.type})`);
          resolve(id);
        }
      });
    });
  }

  // Obtener historial de notificaciones
  getNotifications(limit = 50) {
    return new Promise((resolve, reject) => {
      const sql = `
        SELECT n.*, e.id as e_id, e.trigger_type, e.user_profile, e.latitude, e.longitude, e.accuracy, e.address, e.status as e_status, e.activated_at
        FROM notifications n
        LEFT JOIN emergencies e ON n.emergency_id = e.id
        ORDER BY n.timestamp DESC
        LIMIT ?
      `;

      this.db.all(sql, [limit], (err, rows) => {
        if (err) {
          console.error('❌ Error obteniendo notificaciones:', err.message);
          reject(err);
        } else {
          const notifications = rows.map(row => ({
            id: row.id,
            type: row.type,
            title: row.title,
            message: row.message,
            timestamp: row.timestamp,
            is_read: !!row.is_read,
            emergency: row.emergency_id ? {
              id: row.e_id,
              triggerType: row.trigger_type,
              status: row.e_status,
              activatedAt: row.activated_at,
              userProfile: row.user_profile ? JSON.parse(row.user_profile) : null,
              location: {
                latitude: row.latitude,
                longitude: row.longitude,
                accuracy: row.accuracy,
                address: row.address ? JSON.parse(row.address) : null
              }
            } : null
          }));
          resolve(notifications);
        }
      });
    });
  }

  // Marcar todas como leídas
  markAllNotificationsRead() {
    return new Promise((resolve, reject) => {
      this.db.run("UPDATE notifications SET is_read = 1", [], function (err) {
        if (err) reject(err);
        else resolve(this.changes);
      });
    });
  }

  // Limpiar historial de notificaciones
  clearNotifications() {
    return new Promise((resolve, reject) => {
      this.db.run("DELETE FROM notifications", [], function (err) {
        if (err) reject(err);
        else resolve(this.changes);
      });
    });
  }

  // Obtener estadísticas
  getStats() {
    return new Promise((resolve, reject) => {
      const sql = `
        SELECT 
          COUNT(*) as total,
          SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active,
          SUM(CASE WHEN status = 'attending' THEN 1 ELSE 0 END) as attending,
          SUM(CASE WHEN status = 'resolved' THEN 1 ELSE 0 END) as resolved,
          SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) as cancelled
        FROM emergencies
      `;

      this.db.get(sql, [], (err, row) => {
        if (err) {
          console.error('❌ Error obteniendo estadísticas:', err.message);
          reject(err);
        } else {
          resolve({
            total: row.total || 0,
            active: row.active || 0,
            attending: row.attending || 0,
            resolved: row.resolved || 0,
            cancelled: row.cancelled || 0
          });
        }
      });
    });
  }

  // Parsear emergencia desde la base de datos
  parseEmergencyFromDB(row) {
    return {
      id: row.id,
      ownerUid: row.owner_uid || null,
      triggerType: row.trigger_type,
      status: row.status,
      activatedAt: row.activated_at,
      lastLocationUpdate: row.last_location_update,
      resolvedAt: row.resolved_at,
      cancelledAt: row.cancelled_at,
      resolutionNotes: row.resolution_notes,
      cancellationReason: row.cancellation_reason,
      attendingAt: row.attended_at,
      attendanceNotes: row.attendance_notes,
      assignedOperator: row.attending_operator,
      location: {
        latitude: row.latitude,
        longitude: row.longitude,
        accuracy: row.accuracy,
        source: row.location_source || 'unknown',
        capturedAt: row.location_captured_at || null,
        quality: row.location_quality || 'unknown',
        address: row.address ? JSON.parse(row.address) : null
      },
      userProfile: row.user_profile ? JSON.parse(row.user_profile) : null,
      medicalProfile: row.medical_profile ? JSON.parse(row.medical_profile) : null,
      contacts: row.contacts ? JSON.parse(row.contacts) : null,
      comments: row.comments ? JSON.parse(row.comments) : []
    };
  }

  ensureEmergencyEvidenceTable() {
    return new Promise((resolve, reject) => {
      this.db.run(`CREATE TABLE IF NOT EXISTS emergency_evidence (
        id TEXT PRIMARY KEY, client_evidence_id TEXT UNIQUE, emergency_id TEXT NOT NULL, owner_uid TEXT NOT NULL,
        storage_path TEXT NOT NULL, mime_type TEXT NOT NULL, file_size INTEGER NOT NULL,
        evidence_mode TEXT NOT NULL, started_at TEXT, stopped_at TEXT, uploaded_at TEXT NOT NULL,
        consent_at TEXT NOT NULL, sha256 TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'available',
        FOREIGN KEY (emergency_id) REFERENCES emergencies(id)
      )`, (err) => {
        if (err) return reject(err);
        this.db.run('CREATE INDEX IF NOT EXISTS idx_emergency_evidence_emergency ON emergency_evidence(emergency_id, uploaded_at)', (indexErr) => indexErr ? reject(indexErr) : resolve(true));
      });
    });
  }

  getEmergencyEvidenceByClientId(clientEvidenceId) {
    return this.ensureEmergencyEvidenceTable().then(() => new Promise((resolve, reject) => {
      this.db.get('SELECT * FROM emergency_evidence WHERE client_evidence_id=?', [clientEvidenceId], (err, row) => err ? reject(err) : resolve(row || null));
    }));
  }

  createEmergencyEvidenceRecord(record) {
    return this.ensureEmergencyEvidenceTable().then(() => new Promise((resolve, reject) => {
      this.db.run(`INSERT INTO emergency_evidence
        (id, client_evidence_id, emergency_id, owner_uid, storage_path, mime_type, file_size, evidence_mode, started_at, stopped_at, uploaded_at, consent_at, sha256, status)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'available')`,
        [record.id, record.clientEvidenceId, record.emergencyId, record.ownerUid, record.storagePath, record.mimeType, record.fileSize, record.evidenceMode, record.startedAt, record.stoppedAt, record.uploadedAt, record.consentAt, record.sha256],
        (err) => err ? reject(err) : resolve(record.id));
    }));
  }

  createEmergencyEvidenceRecordWithinLimits(record, limits = {}) {
    return this._runSerializedTransaction(() => this._createEmergencyEvidenceRecordWithinLimits(record, limits));
  }

  _createEmergencyEvidenceRecordWithinLimits(record, limits = {}) {
    return this.ensureEmergencyEvidenceTable().then(() => this.ensureEmergencyEventsTable()).then(() => new Promise((resolve, reject) => {
      const maxRecords = Math.max(1, Number(limits.maxRecords) || 10);
      const maxBytes = Math.max(1, Number(limits.maxBytes) || 500 * 1024 * 1024);
      const self = this;
      const rollbackError = (error) => self.db.run('ROLLBACK', () => reject(error));
      const rollbackResult = (result) => self.db.run('ROLLBACK', () => resolve(result));
      self.db.run('BEGIN IMMEDIATE', (beginError) => {
        if (beginError) return reject(beginError);
        self.db.get('SELECT COUNT(*) AS record_count, COALESCE(SUM(file_size), 0) AS total_bytes FROM emergency_evidence WHERE emergency_id=?', [record.emergencyId], (countError, totals) => {
          if (countError) return rollbackError(countError);
          const count = Number(totals && totals.record_count || 0);
          const totalBytes = Number(totals && totals.total_bytes || 0);
          if (count >= maxRecords || totalBytes + Number(record.fileSize || 0) > maxBytes) return rollbackResult({ status:'limit_exceeded' });
          self.db.run(`INSERT INTO emergency_evidence
            (id, client_evidence_id, emergency_id, owner_uid, storage_path, mime_type, file_size, evidence_mode, started_at, stopped_at, uploaded_at, consent_at, sha256, status)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'available')`,
            [record.id, record.clientEvidenceId, record.emergencyId, record.ownerUid, record.storagePath, record.mimeType, record.fileSize, record.evidenceMode, record.startedAt, record.stoppedAt, record.uploadedAt, record.consentAt, record.sha256], (insertError) => {
              if (insertError) return rollbackError(insertError);
              const eventId = `evidence_upload_${record.clientEvidenceId}`;
              const details = JSON.stringify({ evidenceId:record.id, evidenceMode:record.evidenceMode, evidenceSizeBytes:record.fileSize });
              self.db.run(`INSERT OR IGNORE INTO emergency_events (id, emergency_id, event_type, event_at, actor_type, actor_id, details)
                VALUES (?, ?, 'evidence_uploaded', ?, 'citizen', ?, ?)`,
                [eventId, record.emergencyId, record.uploadedAt, record.ownerUid, details], (eventError) => {
                  if (eventError) return rollbackError(eventError);
                  self.db.run('COMMIT', (commitError) => {
                    if (commitError) return rollbackError(commitError);
                    resolve({ status:'created', evidenceId:record.id });
                  });
                });
            });
        });
      });
    }));
  }

  deleteEmergencyEvidenceRecord(evidenceId) {
    return this.ensureEmergencyEvidenceTable().then(() => new Promise((resolve, reject) => {
      this.db.run('DELETE FROM emergency_evidence WHERE id=?', [evidenceId], function(err) { err ? reject(err) : resolve(this.changes > 0); });
    }));
  }

  getEmergencyEvidenceById(evidenceId, emergencyId) {
    return this.ensureEmergencyEvidenceTable().then(() => new Promise((resolve, reject) => {
      this.db.get('SELECT * FROM emergency_evidence WHERE id=? AND emergency_id=?', [evidenceId, emergencyId], (err, row) => err ? reject(err) : resolve(row || null));
    }));
  }

  getAiOperationalSnapshot(limit = 20) {
    const safeLimit = Math.max(1, Math.min(50, Number(limit) || 20));
    return new Promise((resolve, reject) => {
      this.db.all(`SELECT e.id, e.status, e.trigger_type, e.activated_at, e.location_quality, e.location_captured_at, (SELECT MAX(event_at) FROM emergency_events ee WHERE ee.emergency_id=e.id) AS last_event_at
        FROM emergencies e WHERE e.status IN ('active','attending') ORDER BY e.activated_at DESC LIMIT ?`, [safeLimit], async (err, rows) => {
        if (err) return reject(err);
        try {
          const units = await this.listPoliceUnits();
          resolve({
            emergencies: (rows || []).map(row => ({ id: row.id, status: row.status, triggerType: row.trigger_type, activatedAt: row.activated_at, locationQuality: row.location_quality || 'unknown', locationCapturedAt: row.location_captured_at || null, lastEventAt:row.last_event_at || null })),
            units: (units || []).map(unit => ({ id: unit.id, code: unit.unit_code, department: unit.department, status: unit.status, locationUpdatedAt: unit.location_updated_at || null, hasAssignedAgent: !!unit.agent_assigned }))
          });
        } catch (unitError) { reject(unitError); }
      });
    });
  }

  getEmergencyEvidenceForEmergency(emergencyId) {
    return this.ensureEmergencyEvidenceTable().then(() => new Promise((resolve, reject) => {
      this.db.all(`SELECT id, emergency_id, file_size, mime_type, evidence_mode, started_at, stopped_at, uploaded_at, sha256, status
        FROM emergency_evidence WHERE emergency_id=? ORDER BY uploaded_at ASC`, [emergencyId], (err, rows) => err ? reject(err) : resolve(rows || []));
    }));
  }

  // =============================================
  // MÉTODOS DE ANALÍTICAS
  // =============================================

  // Obtener tendencias de emergencias por período
  getEmergencyTrends(days = 30) {
    return new Promise((resolve, reject) => {
      const sql = `
        SELECT 
          DATE(activated_at) as date,
          COUNT(*) as total,
          SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active,
          SUM(CASE WHEN status = 'resolved' THEN 1 ELSE 0 END) as resolved,
          SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) as cancelled,
          SUM(CASE WHEN status = 'attending' THEN 1 ELSE 0 END) as attending
        FROM emergencies 
        WHERE activated_at >= datetime('now', '-${days} days')
        GROUP BY DATE(activated_at)
        ORDER BY date DESC
        LIMIT ${days}
      `;

      this.db.all(sql, [], (err, rows) => {
        if (err) {
          console.error('❌ Error obteniendo tendencias:', err.message);
          reject(err);
        } else {
          const trends = rows.map(row => ({
            date: new Date(row.date).toLocaleDateString('es-ES', { day: '2-digit', month: '2-digit' }),
            total: row.total || 0,
            active: row.active || 0,
            resolved: row.resolved || 0,
            cancelled: row.cancelled || 0,
            attending: row.attending || 0
          }));
          console.log(`✅ Tendencias obtenidas para ${days} días:`, trends.length, 'registros');
          resolve(trends.reverse()); // Orden cronológico
        }
      });
    });
  }

  // Obtener tiempos de respuesta promedio
  getResponseTimes(days = 7) {
    return new Promise((resolve, reject) => {
      const sql = `
        SELECT 
          strftime('%w', activated_at) as day_of_week,
          strftime('%Y-%m-%d', activated_at) as date,
          AVG(
            CASE 
              WHEN resolved_at IS NOT NULL THEN 
                (julianday(resolved_at) - julianday(activated_at)) * 24 * 60
              ELSE NULL 
            END
          ) as avg_response_time,
          COUNT(*) as emergencies
        FROM emergencies 
        WHERE activated_at >= datetime('now', '-${days} days')
          AND resolved_at IS NOT NULL
        GROUP BY DATE(activated_at)
        ORDER BY date DESC
        LIMIT ${days}
      `;

      this.db.all(sql, [], (err, rows) => {
        if (err) {
          console.error('❌ Error obteniendo tiempos de respuesta:', err.message);
          reject(err);
        } else {
          const dayNames = ['Dom', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb'];
          const responseTimes = rows.map(row => ({
            day: dayNames[row.day_of_week] || 'N/A',
            avgResponseTime: Math.round(row.avg_response_time || 0),
            emergencies: row.emergencies || 0,
            date: row.date
          }));
          console.log(`✅ Tiempos de respuesta obtenidos para ${days} días:`, responseTimes.length, 'registros');
          resolve(responseTimes.reverse());
        }
      });
    });
  }

  // Obtener estadísticas de ubicaciones
  getLocationStats(days = 30) {
    return new Promise((resolve, reject) => {
      const sql = `
        SELECT 
          COALESCE(
            JSON_EXTRACT(address, '$.neighborhood'),
            JSON_EXTRACT(address, '$.city'),
            JSON_EXTRACT(address, '$.state'),
            'Ubicación desconocida'
          ) as location,
          COUNT(*) as count
        FROM emergencies 
        WHERE activated_at >= datetime('now', '-${days} days')
          AND address IS NOT NULL
        GROUP BY location
        ORDER BY count DESC
        LIMIT 10
      `;

      this.db.all(sql, [], (err, rows) => {
        if (err) {
          console.error('❌ Error obteniendo estadísticas de ubicaciones:', err.message);
          reject(err);
        } else {
          const total = rows.reduce((sum, row) => sum + row.count, 0);
          const locations = rows.map(row => ({
            location: row.location || 'Ubicación desconocida',
            count: row.count || 0,
            percentage: total > 0 ? Math.round((row.count / total) * 100 * 10) / 10 : 0
          }));
          console.log(`✅ Estadísticas de ubicaciones obtenidas para ${days} días:`, locations.length, 'ubicaciones');
          resolve(locations);
        }
      });
    });
  }

  // Obtener estadísticas de tipos de emergencia
  getTriggerTypeStats(days = 30) {
    return new Promise((resolve, reject) => {
      const sql = `
        SELECT 
          CASE 
            WHEN trigger_type = 'panic_button' THEN 'Botón de Pánico'
            WHEN trigger_type = 'medical' THEN 'Emergencia Médica'
            WHEN trigger_type = 'accident' THEN 'Accidente'
            WHEN trigger_type = 'fire' THEN 'Incendio'
            WHEN trigger_type = 'theft' THEN 'Robo'
            ELSE 'Otros'
          END as type,
          COUNT(*) as count
        FROM emergencies 
        WHERE activated_at >= datetime('now', '-${days} days')
        GROUP BY trigger_type
        ORDER BY count DESC
      `;

      this.db.all(sql, [], (err, rows) => {
        if (err) {
          console.error('❌ Error obteniendo tipos de emergencia:', err.message);
          reject(err);
        } else {
          const total = rows.reduce((sum, row) => sum + row.count, 0);
          const colors = ['#ef4444', '#f97316', '#eab308', '#22c55e', '#3b82f6', '#6b7280'];

          const triggerTypes = rows.map((row, index) => ({
            type: row.type || 'Otros',
            count: row.count || 0,
            percentage: total > 0 ? Math.round((row.count / total) * 100 * 10) / 10 : 0,
            color: colors[index % colors.length]
          }));

          console.log(`✅ Tipos de emergencia obtenidos para ${days} días:`, triggerTypes.length, 'tipos');
          resolve(triggerTypes);
        }
      });
    });
  }

  // Obtener estadísticas generales
  getGeneralStats(days = 30) {
    return new Promise((resolve, reject) => {
      const sql = `
        SELECT 
          COUNT(*) as totalEmergencies,
          AVG(
            CASE 
              WHEN resolved_at IS NOT NULL THEN 
                (julianday(resolved_at) - julianday(activated_at)) * 24 * 60
              ELSE NULL 
            END
          ) as avgResponseTime,
          (
            SELECT COUNT(*) * 100.0 / NULLIF(
              (SELECT COUNT(*) FROM emergencies 
               WHERE activated_at >= datetime('now', '-${days} days')), 0
            )
            FROM emergencies 
            WHERE activated_at >= datetime('now', '-${days} days')
              AND status = 'resolved'
          ) as resolutionRate,
          (
            SELECT trigger_type
            FROM emergencies 
            WHERE activated_at >= datetime('now', '-${days} days')
            GROUP BY trigger_type
            ORDER BY COUNT(*) DESC
            LIMIT 1
          ) as mostCommonTrigger
        FROM emergencies 
        WHERE activated_at >= datetime('now', '-${days} days')
      `;

      this.db.get(sql, [], (err, row) => {
        if (err) {
          console.error('❌ Error obteniendo estadísticas generales:', err.message);
          reject(err);
        } else {
          const triggerTypeNames = {
            'panic_button': 'Botón de Pánico',
            'medical': 'Emergencia Médica',
            'accident': 'Accidente',
            'fire': 'Incendio',
            'theft': 'Robo'
          };

          const stats = {
            totalEmergencies: row?.totalEmergencies || 0,
            avgResponseTime: Math.round(row?.avgResponseTime || 0),
            resolutionRate: Math.round((row?.resolutionRate || 0) * 10) / 10,
            mostCommonTrigger: triggerTypeNames[row?.mostCommonTrigger] || 'N/A'
          };

          console.log(`✅ Estadísticas generales obtenidas para ${days} días:`, stats);
          resolve(stats);
        }
      });
    });
  }

  // --- Usuarios institucionales y auditoría persistente ---
  _userFromRow(row) {
    if (!row) return null;
    return {
      id: row.id, username: row.username, email: row.email || '',
      firstName: row.first_name, lastName: row.last_name, role: row.role,
      phone: row.phone || undefined, department: row.department || undefined,
      isActive: !!row.is_active, lastLogin: row.last_login || undefined,
      createdAt: row.created_at, updatedAt: row.updated_at
    };
  }

  getUserByUsername(username) {
    return new Promise((resolve, reject) => this.db.get('SELECT * FROM auth_users WHERE username = ? COLLATE NOCASE', [username], (e, r) => e ? reject(e) : resolve(r || null)));
  }
  getUserById(id) {
    return new Promise((resolve, reject) => this.db.get('SELECT * FROM auth_users WHERE id = ?', [id], (e, r) => e ? reject(e) : resolve(this._userFromRow(r))));
  }
  listUsers() {
    return new Promise((resolve, reject) => this.db.all('SELECT * FROM auth_users ORDER BY created_at DESC', [], (e, rows) => e ? reject(e) : resolve(rows.map(r => this._userFromRow(r)))));
  }
  createAuthUser(user) {
    return new Promise((resolve, reject) => {
      const now = new Date().toISOString();
      const id = user.id || `usr_${require('crypto').randomUUID()}`;
      this.db.run(`INSERT INTO auth_users (id,username,email,first_name,last_name,role,password_hash,password_salt,phone,department,is_active,created_at,updated_at)
        VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)`, [id,user.username,user.email || '',user.firstName,user.lastName,user.role,user.passwordHash,user.passwordSalt,user.phone || null,user.department || null,user.isActive === false ? 0 : 1,now,now], function(e) {
          if (e) return reject(e);
          resolve(id);
        });
    });
  }
  updateAuthUser(id, fields) {
    return new Promise((resolve, reject) => {
      const allowed = ['username','email','first_name','last_name','role','phone','department','is_active','password_hash','password_salt'];
      const entries = Object.entries(fields).filter(([k,v]) => allowed.includes(k) && v !== undefined);
      if (!entries.length) return this.getUserById(id).then(resolve, reject);
      entries.push(['updated_at', new Date().toISOString()]);
      const sql = `UPDATE auth_users SET ${entries.map(([k]) => `${k} = ?`).join(', ')} WHERE id = ?`;
      this.db.run(sql, [...entries.map(([,v]) => v), id], (e) => {
        if (e) return reject(e);
        this.getUserById(id).then(resolve, reject);
      });
    });
  }
  updateUserLastLogin(id) {
    const now = new Date().toISOString();
    return new Promise((resolve, reject) => this.db.run('UPDATE auth_users SET last_login = ?, updated_at = ? WHERE id = ?', [now,now,id], e => e ? reject(e) : resolve(now)));
  }
  countActiveAdmins() {
    return new Promise((resolve, reject) => this.db.get("SELECT COUNT(*) AS count FROM auth_users WHERE role='admin' AND is_active=1", [], (e,r) => e ? reject(e) : resolve(r.count)));
  }
  countUsers() {
    return new Promise((resolve, reject) => this.db.get('SELECT COUNT(*) AS count FROM auth_users', [], (e,r) => e ? reject(e) : resolve(r.count)));
  }
  ensureBootstrapAdmin(config) {
    return this.schemaReady.then(() => this.countUsers()).then(count => {
      if (count > 0) return false;
      if (!config.username || !config.password) throw new Error('No hay usuarios registrados: configure SOSPY_ADMIN_USERNAME y SOSPY_ADMIN_PASSWORD para crear el primer administrador.');
      if (!/^[a-zA-Z0-9._-]{3,40}$/.test(config.username) || config.password.length < 12 || config.password.length > 256) throw new Error('Credenciales iniciales inválidas: usuario 3-40 caracteres y contraseña de 12-256 caracteres.');
      const crypto = require('crypto');
      const salt = crypto.randomBytes(16).toString('hex');
      const hash = crypto.scryptSync(config.password, salt, 64).toString('hex');
      return this.createAuthUser({ username: config.username, email: '', firstName: 'Administrador', lastName: 'S.O.S.PY', role: 'admin', passwordHash: hash, passwordSalt: salt, isActive: true }).then(() => true);
    });
  }
  addAuditLog(log) {
    return new Promise((resolve, reject) => this.db.run(`INSERT INTO auth_audit_logs (id,user_id,username,action,resource,details,success,ip_address,created_at) VALUES (?,?,?,?,?,?,?,?,?)`, [log.id || `aud_${require('crypto').randomUUID()}`,log.userId || null,log.username || 'system',log.action,log.resource,log.details,log.success === false ? 0 : 1,log.ipAddress || null,log.timestamp || new Date().toISOString()], e => e ? reject(e) : resolve(true)));
  }
  getAuditLogs(filters = {}) {
    return new Promise((resolve, reject) => {
      let sql = 'SELECT * FROM auth_audit_logs WHERE 1=1'; const params = [];
      if (filters.userId) { sql += ' AND user_id = ?'; params.push(filters.userId); }
      if (filters.dateFrom) { sql += ' AND created_at >= ?'; params.push(filters.dateFrom); }
      if (filters.dateTo) { sql += ' AND created_at <= ?'; params.push(filters.dateTo); }
      sql += ' ORDER BY created_at DESC LIMIT 1000';
      this.db.all(sql, params, (e, rows) => e ? reject(e) : resolve(rows.map(r => ({id:r.id,userId:r.user_id || 'system',username:r.username,action:r.action,resource:r.resource,details:r.details,timestamp:r.created_at,ipAddress:r.ip_address || undefined,success:!!r.success}))));
    });
  }

  // API pública probada en database_path.test.js: cierre ordenado y propagación de errores.
  // Esperar inicialización y transacciones pendientes; conservar el error de SQLite.
  close() {
    if (this.closePromise) return this.closePromise;
    if (!this.db) return Promise.resolve();

    this.closing = true;
    const connection = this.db;
    this.closePromise = (async () => {
      // Una inicialización fallida también debe permitir cerrar el handle abierto.
      await this.schemaReady.catch(() => undefined);
      this.connectionGate.stop();
      await this.connectionGate.drain();
      await new Promise((resolve, reject) => {
        connection.close((error) => error ? reject(error) : resolve());
      });
      if (this.db === connection) this.db = null;
      console.log('✅ Base de datos cerrada');
    })().catch((error) => {
      // Si SQLite rechaza el cierre, se permite reintentar y se propaga el error original.
      this.closePromise = null;
      this.closing = false;
      this.connectionGate.reopenAfterCloseError();
      console.error('❌ Error cerrando base de datos:', error.message);
      throw error;
    });
    return this.closePromise;
  }
}

module.exports = EmergencyDatabase;
