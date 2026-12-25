export class ImeTextDiff {
  backspaces: number = 0;
  inserted: string = '';

  constructor(backspaces: number, inserted: string) {
    this.backspaces = backspaces;
    this.inserted = inserted;
  }
}

export const IME_SENTINEL: string = '\u200B';

/**
 * Computes the minimal (backspaces, inserted) edit to transform `prevRaw` into `nextRaw`
 * for a hidden TextInput seeded with `IME_SENTINEL` (`\u200B`).
 *
 * - If `nextRaw` is empty (the sentinel itself was deleted via Backspace), returns
 *   `backspaces = max(1, prevClean.length)` and `inserted = ''`.
 * - Otherwise strips `IME_SENTINEL` from both strings, finds the longest common prefix,
 *   and emits only the exact number of deleted characters and newly inserted suffix.
 */
export function computeImeTextDiff(prevRaw: string, nextRaw: string): ImeTextDiff {
  const prevClean = prevRaw.split(IME_SENTINEL).join('');
  const nextClean = nextRaw.split(IME_SENTINEL).join('');

  if (nextRaw.length === 0) {
    return new ImeTextDiff(Math.max(1, prevClean.length), '');
  }

  let prefix = 0;
  const maxPrefix = Math.min(prevClean.length, nextClean.length);
  while (prefix < maxPrefix && prevClean.charCodeAt(prefix) === nextClean.charCodeAt(prefix)) {
    prefix += 1;
  }

  const backspaces = prevClean.length - prefix;
  const inserted = nextClean.substring(prefix);
  return new ImeTextDiff(backspaces, inserted);
}
