'use strict';
const assert = require('assert');
const { enqueueMobileMessage } = require('../mobile_message_queue');

(async () => {
  const socket = { data: {} };
  const order = [];
  let releaseFirst;
  const firstGate = new Promise(resolve => { releaseFirst = resolve; });

  enqueueMobileMessage(socket, async () => {
    order.push('sos-start');
    await firstGate;
    order.push('sos-persisted');
  });
  const second = enqueueMobileMessage(socket, async () => {
    order.push('location-persisted');
  });

  await Promise.resolve();
  assert.deepStrictEqual(order, ['sos-start']);
  releaseFirst();
  await second;
  assert.deepStrictEqual(order, ['sos-start', 'sos-persisted', 'location-persisted']);
  console.log('PASS: SOS se procesa y persiste antes de la ubicación en la misma conexión');
})().catch(error => { console.error(error); process.exit(1); });
