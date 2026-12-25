import { pibAdapter } from './pib.ts';
import { rbiAdapter } from './rbi.ts';
import type { SourceAdapter } from './types.ts';

const disabledStub = (id: string, name: string): SourceAdapter => ({
  id,
  name,
  defaultEnabled: false,
  async fetchItems() {
    return [];
  },
});

export const SOURCE_ADAPTERS: SourceAdapter[] = [
  pibAdapter,
  rbiAdapter,
  disabledStub('isro', 'ISRO'),
  disabledStub('mahasamvad', 'Mahasamvad / DGIPR (OFF until permission)'),
];
