'use strict';
const assert = require('assert');
const { recommendPoliceUnits } = require('../police_unit_recommendations');
const now = Date.parse('2026-12-17T12:00:00Z');
const units = [
  {id:'u-near',unit_code:'M-01',department:'Central',status:'available',agent_assigned:1,latitude:-25.3001,longitude:-57.6001,location_updated_at:'2026-12-17T11:59:30Z',location_accuracy:12,location_source:'gps'},
  {id:'u-far',unit_code:'M-02',department:'Central',status:'available',agent_assigned:1,latitude:-25.31,longitude:-57.61,location_updated_at:'2026-12-17T11:59:30Z',location_accuracy:35,location_source:'gps'},
  {id:'u-stale',unit_code:'M-03',department:'Central',status:'available',agent_assigned:1,latitude:-25.3002,longitude:-57.6002,location_updated_at:'2026-12-17T11:50:00Z',location_accuracy:10},
  {id:'u-inaccurate',unit_code:'M-04',department:'Central',status:'available',agent_assigned:1,latitude:-25.3002,longitude:-57.6002,location_updated_at:'2026-12-17T11:59:30Z',location_accuracy:250},
  {id:'u-unstaffed',unit_code:'M-05',department:'Central',status:'available',agent_assigned:0,latitude:-25.3,longitude:-57.6,location_updated_at:'2026-12-17T11:59:30Z',location_accuracy:10},
  {id:'u-busy',unit_code:'M-06',department:'Central',status:'en_route',agent_assigned:1,latitude:-25.3,longitude:-57.6,location_updated_at:'2026-12-17T11:59:30Z',location_accuracy:10}
];
const result = recommendPoliceUnits({ emergencyLocation:{latitude:-25.3,longitude:-57.6}, units, now });
assert.deepStrictEqual(result.recommendations.map(unit=>unit.unitId), ['u-near','u-far']);
assert.strictEqual(result.excluded.stale,1);
assert.strictEqual(result.excluded.inaccurate,1);
assert.strictEqual(result.excluded.unstaffed,1);
assert.strictEqual(result.excluded.unavailable,1);
assert.strictEqual(recommendPoliceUnits({emergencyLocation:null,units,now}).reason,'emergency_location_unavailable');
assert.strictEqual(recommendPoliceUnits({emergencyLocation:{latitude:'',longitude:''},units,now}).reason,'emergency_location_unavailable');
assert.strictEqual(recommendPoliceUnits({emergencyLocation:{latitude:-25.3,longitude:-57.6},units:[],now}).reason,'no_trusted_available_units');
console.log('police_unit_recommendations.test.js: PASS');
