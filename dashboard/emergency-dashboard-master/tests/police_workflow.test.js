'use strict';
const assert = require('assert');
const { canTransitionAssignment } = require('../police_workflow');
assert.strictEqual(canTransitionAssignment('assigned', 'en_route'), true);
assert.strictEqual(canTransitionAssignment('en_route', 'on_scene'), true);
assert.strictEqual(canTransitionAssignment('assigned', 'on_scene'), false);
assert.strictEqual(canTransitionAssignment('on_scene', 'en_route'), false);
assert.strictEqual(canTransitionAssignment('completed', 'on_scene'), false);
console.log('police_workflow.test.js: PASS');
