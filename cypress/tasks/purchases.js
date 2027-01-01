// Cypress queues browser commands, so launch the two stock requests in Node.
async function sendM6ConcurrentPurchases(baseUrl, { plantId, tokens }) {
  if (!Number.isSafeInteger(plantId) || plantId < 1 || !Array.isArray(tokens)
      || tokens.length !== 2 || tokens.some((token) => typeof token !== 'string' || !token)) {
    throw new Error('Expected a plant ID and two Client tokens.');
  }
  const url = new URL('/api/client/purchases', baseUrl);
  const requests = tokens.map(async (token) => {
    const response = await fetch(url, {
      method: 'POST',
      headers: { Authorization: 'Bearer ' + token, 'Content-Type': 'application/json' },
      body: JSON.stringify({ plantId, quantity: 1 }),
      signal: AbortSignal.timeout(15000),
    });
    return { status: response.status, body: await response.json() };
  });
  const outcomes = await Promise.allSettled(requests);
  return outcomes.map((outcome) => {
    if (outcome.status === 'rejected') throw outcome.reason;
    return outcome.value;
  });
}

module.exports = { sendM6ConcurrentPurchases };
