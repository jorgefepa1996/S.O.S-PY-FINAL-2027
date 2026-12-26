'use strict';

/** Serialize asynchronous messages for one authenticated mobile socket. */
function enqueueMobileMessage(socket, task, onError) {
  if (!socket.data) socket.data = {};
  const previous = socket.data.mobileMessageQueue || Promise.resolve();
  socket.data.mobileMessageQueue = previous
    .then(() => task())
    .catch((error) => {
      if (typeof onError === 'function') onError(error);
    });
  return socket.data.mobileMessageQueue;
}

module.exports = { enqueueMobileMessage };
