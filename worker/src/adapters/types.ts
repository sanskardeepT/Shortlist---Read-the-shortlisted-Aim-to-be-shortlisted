import type { RawNewsItem } from '../types.ts';

export interface SourceAdapter {
  id: string;
  name: string;
  defaultEnabled: boolean;
  fetchItems(): Promise<RawNewsItem[]>;
}
