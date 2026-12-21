import '@testing-library/jest-dom';

// Node 22+ emits an undefined `localStorage` stub when `--localstorage-file`
// is not provided, overriding jsdom's Storage. Provide a minimal in-memory
// Storage polyfill whenever `localStorage.clear` is unavailable.
if (
  typeof globalThis.localStorage === 'undefined' ||
  typeof globalThis.localStorage?.clear !== 'function'
) {
  const store = new Map<string, string>();
  const memoryStorage: Storage = {
    get length() {
      return store.size;
    },
    clear() {
      store.clear();
    },
    getItem(key: string) {
      return store.has(key) ? store.get(key)! : null;
    },
    key(index: number) {
      return Array.from(store.keys())[index] ?? null;
    },
    removeItem(key: string) {
      store.delete(key);
    },
    setItem(key: string, value: string) {
      store.set(key, String(value));
    },
  };
  Object.defineProperty(globalThis, 'localStorage', {
    value: memoryStorage,
    configurable: true,
    writable: true,
  });
}

