'use strict';
const assert = require('assert');
const { createRateLimiter } = require('../rate_limit');
const limiter = createRateLimiter({ windowMs:60000, maxRequests:2, keyGenerator:req=>req.ip });
function response(){ return { statusCode:200, headers:{}, setHeader(k,v){this.headers[k]=v;}, status(n){this.statusCode=n;return this;}, json(body){this.body=body;return this;} }; }
let nextCount=0;
for(let i=0;i<2;i++){ const res=response(); limiter({ip:'test-ip',method:'GET'},res,()=>nextCount++); assert.strictEqual(res.statusCode,200); }
const blocked=response(); limiter({ip:'test-ip',method:'GET'},blocked,()=>nextCount++);
assert.strictEqual(blocked.statusCode,429); assert.ok(blocked.headers['Retry-After']);
const other=response(); limiter({ip:'other-ip',method:'GET'},other,()=>nextCount++); assert.strictEqual(other.statusCode,200);
console.log('rate_limit.test.js: PASS');
