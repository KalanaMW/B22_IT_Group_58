// Values kept during ONE scenario: the token in use, the last response and the IDs of created data.
// It is emptied before every scenario, so scenarios never depend on each other.
const empty = () => ({ token: null, response: null, ids: {} });

export let store = empty();

export function clearStore() {
  store = empty();
}

export function saveId(name, id) {
  store.ids[name] = id;
}

/**
 * Replaces placeholders with real IDs:
 *   {category:Foliage}   {plant:Snake Plant}   {user:nimal_01}   {plantId} (saved from a response)
 */
export function fillIds(text) {
  return text.replace(/\{([A-Za-z]\w*(?::[^{}]+)?)\}/g, (whole, name) => {
    if (!(name in store.ids)) {
      throw new Error(`Unknown placeholder ${whole}. Known: ${Object.keys(store.ids).join(', ') || 'none'}`);
    }
    return store.ids[name];
  });
}
