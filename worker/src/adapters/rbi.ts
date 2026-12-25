import type { RawNewsItem } from '../types.ts';
import { parsePibRssXml } from './pib.ts';
import type { SourceAdapter } from './types.ts';

const RBI_RSS_URL = 'https://rbi.org.in/pressreleases_rss.xml';

export const rbiAdapter: SourceAdapter = {
  id: 'rbi',
  name: 'RBI Press Releases',
  defaultEnabled: true,
  async fetchItems(): Promise<RawNewsItem[]> {
    const res = await fetch(RBI_RSS_URL, {
      headers: {
        'User-Agent': 'Mozilla/5.0',
        Accept: 'application/rss+xml, application/xml, text/xml',
      },
    });
    if (!res.ok) {
      throw new Error(`RBI RSS HTTP ${res.status}`);
    }
    const xml = await res.text();
    return parsePibRssXml(xml).map((item) => ({
      ...item,
      source_id: 'rbi',
    }));
  },
};
