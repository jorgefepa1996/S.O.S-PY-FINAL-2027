'use strict';

const { AsyncLocalStorage } = require('node:async_hooks');

// One connection is shared by independent HTTP/socket handlers. SQLite's
// transaction belongs to the connection, not the individual handler. Keep
// unrelated statements outside a transaction until its owner has finished.
class ConnectionGate {
  constructor() {
    this.scope = new AsyncLocalStorage();
    this.tail = Promise.resolve();
    this.failure = null;
    this.accepting = true;
  }

  enqueue(task) {
    if (!this.accepting) return Promise.reject(this.failure || new Error('La conexión SQLite se está cerrando o ya fue cerrada'));
    const operation = this.tail.then(task);
    this.tail = operation.then(() => undefined, () => undefined);
    return operation;
  }

  transaction(task) {
    if (this.scope.getStore()?.active) return Promise.reject(new Error('Transacción SQLite anidada no permitida'));
    return this.enqueue(() => {
      if (this.failure) throw this.failure;
      const owner = {active: true};
      return this.scope.run(owner, async () => {
        try { return await task(); }
        finally { owner.active = false; }
      });
    });
  }

  wrap(connection) {
    const gate = this;
    for (const method of ['run', 'get', 'all', 'exec']) {
      const native = connection[method].bind(connection);
      connection[method] = function (...args) {
        const callback = args.pop();
        if (typeof callback !== 'function') throw new TypeError('La operación SQLite requiere callback');
        const owner = gate.scope.getStore();
        if (owner?.active) {
          // Reenter the transaction's async context even when a native
          // driver does not propagate AsyncLocalStorage through callbacks.
          try {
            native(...args, function (...result) {
              gate.scope.run(owner, () => callback.apply(this, result));
            });
          } catch (error) {
            queueMicrotask(() => gate.scope.run(owner, () => callback(error)));
          }
          return connection;
        }

        let delivered = false;
        const deliver = (context, result) => {
          if (delivered) return;
          delivered = true;
          gate.scope.run(undefined, () => callback.apply(context, result));
        };
        gate.enqueue(() => new Promise(resolve => {
          if (gate.failure) {
            resolve();
            deliver(connection, [gate.failure]);
            return;
          }
          try {
            native(...args, function (...result) {
              // The callback may schedule the next statement. It runs
              // outside the transaction scope and does not hold this slot.
              resolve();
              deliver(this, result);
            });
          } catch (error) {
            resolve();
            deliver(connection, [error]);
          }
        })).catch(error => deliver(connection, [error]));
        return connection;
      };
    }
    return connection;
  }

  stop(error = null) {
    this.accepting = false;
    if (error) this.failure = error;
  }

  reopenAfterCloseError() {
    if (!this.failure) this.accepting = true;
  }

  drain() { return this.tail; }
}

module.exports = { ConnectionGate };
