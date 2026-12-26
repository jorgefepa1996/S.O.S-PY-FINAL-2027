'use strict';
const assert = require('assert');
const { validateAudioTranscriptionRequest } = require('../ai_audio_policy');
assert.strictEqual(validateAudioTranscriptionRequest('audio/webm;codecs=opus', 1024), null);
assert.strictEqual(validateAudioTranscriptionRequest('audio/mp4', 1024), null);
assert.ok(validateAudioTranscriptionRequest('video/mp4', 1024));
assert.ok(validateAudioTranscriptionRequest('audio/webm', 20*1024*1024+1));
assert.ok(validateAudioTranscriptionRequest('audio/webm', 0));
console.log('ai_audio_policy.test.js: PASS');
