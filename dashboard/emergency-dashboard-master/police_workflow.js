'use strict';
const ALLOWED_TRANSITIONS = Object.freeze({ assigned: ['assigned', 'en_route'], en_route: ['en_route', 'on_scene'], on_scene: ['on_scene'] });
function canTransitionAssignment(current, next) { return Boolean(ALLOWED_TRANSITIONS[current] && ALLOWED_TRANSITIONS[current].includes(next)); }
module.exports = { canTransitionAssignment, ALLOWED_TRANSITIONS };
