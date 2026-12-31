'use strict';

const assert = require('assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const EmergencyDatabase = require('../database');

async function main() {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'sospy-dispatch-integration-'));
  const previous = {
    database: process.env.SOSPY_DATABASE_PATH,
    migrationBackup: process.env.SOSPY_MIGRATION_BACKUP_DIR
  };
  const databasePath = path.join(root, 'data', 'dispatch.sqlite');
  let database;

  try {
    process.env.SOSPY_DATABASE_PATH = databasePath;
    process.env.SOSPY_MIGRATION_BACKUP_DIR = path.join(root, 'migration-backups');
    database = new EmergencyDatabase();
    await database.schemaReady;
    await database.authReady;

    const emergencyId = 'EMG_E2E_DISPATCH_TEST';
    const citizenUid = 'citizen-demo-uid-001';
    const agentUid = 'police-demo-uid-001';
    const unitId = 'unit_12345678-1234-4234-8234-123456789012';

    const inserted = await database.createEmergency({
      id: emergencyId,
      ownerUid: citizenUid,
      triggerType: 'manual',
      status: 'active',
      activatedAt: new Date().toISOString(),
      location: { latitude: -25.2637, longitude: -57.5759, accuracy: 10, quality: 'high', source: 'test' },
      userProfile: { fullName: 'Ciudadano ficticio de prueba' },
      medicalProfile: {},
      contacts: [],
      comments: []
    });
    assert.strictEqual(inserted, 1, 'citizen SOS must be persisted exactly once');

    const persistedEmergency = await database.getEmergencyById(emergencyId);
    assert.ok(persistedEmergency, 'dashboard must be able to read the persisted emergency');
    assert.strictEqual(persistedEmergency.ownerUid, citizenUid);
    assert.strictEqual(persistedEmergency.status, 'active');

    await database.savePoliceUnit({
      id: unitId,
      unitCode: 'DEMO-911',
      department: 'Unidad ficticia de pruebas',
      status: 'available'
    });
    const boundAgent = await database.bindPoliceAgent(unitId, agentUid);
    assert.ok(boundAgent, 'test agent must be bound to the demo unit');

    const assignment = await database.assignPoliceUnit(emergencyId, unitId, 'dashboard-test-operator');
    assert.ok(assignment && assignment.assignmentId, 'dashboard must create a police assignment');
    assert.strictEqual(assignment.status, 'assigned');

    const policeInbox = await database.getPoliceAssignmentsForUnit(unitId);
    assert.strictEqual(policeInbox.length, 1, 'police app inbox must receive one active assignment');
    assert.strictEqual(policeInbox[0].emergency_id, emergencyId);
    assert.strictEqual(policeInbox[0].status, 'assigned');

    await database.recordEmergencyEvent({
      id: 'evt_demo_police_ack_001',
      emergencyId,
      type: 'police_assignment_acknowledged',
      actorType: 'police_agent',
      actorId: agentUid,
      details: { unitCode: 'DEMO-911', assignmentStatus: 'assigned' }
    });
    const ackEvents = await database.getEmergencyEvents(emergencyId);
    assert.ok(ackEvents.some(event => event.id === 'evt_demo_police_ack_001'), 'police acknowledgement must be auditable');

    const enRoute = await database.transitionPoliceAssignment(
      assignment.assignmentId, unitId, 'en_route', agentUid, 'demo-event-enroute-001'
    );
    assert.strictEqual(enRoute.success, true);
    assert.strictEqual(enRoute.status, 'en_route');

    const onScene = await database.transitionPoliceAssignment(
      assignment.assignmentId, unitId, 'on_scene', agentUid, 'demo-event-onscene-001'
    );
    assert.strictEqual(onScene.success, true);
    assert.strictEqual(onScene.status, 'on_scene');

    const invalidBackwardsTransition = await database.transitionPoliceAssignment(
      assignment.assignmentId, unitId, 'en_route', agentUid, 'demo-event-invalid-001'
    );
    assert.strictEqual(invalidBackwardsTransition.invalidTransition, true, 'invalid status regression must be rejected');

    const dashboardAssignments = await database.getEmergencyUnitAssignments(emergencyId);
    assert.strictEqual(dashboardAssignments.length, 1);
    assert.strictEqual(dashboardAssignments[0].status, 'on_scene');
    assert.strictEqual(dashboardAssignments[0].unit_code, 'DEMO-911');

    const finalPoliceInbox = await database.getPoliceAssignmentsForUnit(unitId);
    assert.strictEqual(finalPoliceInbox[0].status, 'on_scene');

    const timeline = await database.getEmergencyEvents(emergencyId);
    assert.ok(timeline.some(event => event.event_type === 'police_unit_assigned'));
    assert.ok(timeline.some(event => event.event_type === 'police_unit_en_route'));
    assert.ok(timeline.some(event => event.event_type === 'police_unit_on_scene'));

    console.log('PASS: ciudadano → SQLite → consulta Dashboard → asignación → bandeja policial → ACK auditado → en_route → on_scene → Dashboard actualizado');
  } finally {
    if (database) await database.close();
    if (previous.database === undefined) delete process.env.SOSPY_DATABASE_PATH;
    else process.env.SOSPY_DATABASE_PATH = previous.database;
    if (previous.migrationBackup === undefined) delete process.env.SOSPY_MIGRATION_BACKUP_DIR;
    else process.env.SOSPY_MIGRATION_BACKUP_DIR = previous.migrationBackup;
    fs.rmSync(root, { recursive: true, force: true });
  }
}

main().catch(error => {
  console.error('FAIL: dispatch persistence integration:', error);
  process.exitCode = 1;
});
