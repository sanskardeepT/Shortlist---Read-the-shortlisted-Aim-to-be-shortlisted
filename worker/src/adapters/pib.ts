import type { RawNewsItem } from '../types.ts';
import type { SourceAdapter } from './types.ts';

const PIB_RSS_URL = 'https://www.pib.gov.in/RssMain.aspx?ModId=6&Lang=1&Regid=3';
const MAX_ITEMS_PER_RUN = 10;

function decodeXmlEntities(input: string): string {
  return input
    .replace(/<!\[CDATA\[([\s\S]*?)\]\]>/g, '$1')
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&#39;|&apos;/g, "'")
    .replace(/<[^>]+>/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function extractTag(block: string, tag: string): string {
  const re = new RegExp(`<${tag}[^>]*>([\\s\\S]*?)<\\/${tag}>`, 'i');
  const match = block.match(re);
  return match ? decodeXmlEntities(match[1]) : '';
}

export function parsePibRssXml(xml: string): RawNewsItem[] {
  const items: RawNewsItem[] = [];
  const itemMatches = xml.match(/<item\b[^>]*>[\s\S]*?<\/item>/gi) ?? [];

  for (const block of itemMatches.slice(0, MAX_ITEMS_PER_RUN)) {
    const title = extractTag(block, 'title');
    const link = extractTag(block, 'link');
    const description = extractTag(block, 'description');
    const pubDateRaw = extractTag(block, 'pubDate');

    if (!title || !link) continue;

    let publishedAt = new Date().toISOString();
    if (pubDateRaw) {
      const parsed = new Date(pubDateRaw);
      if (!Number.isNaN(parsed.getTime())) {
        publishedAt = parsed.toISOString();
      }
    }

    items.push({
      source_id: 'pib',
      source_url: link,
      source_title: title,
      published_at: publishedAt,
      raw_excerpt: (description || title).slice(0, 1500),
    });
  }

  return items;
}

export const pibAdapter: SourceAdapter = {
  id: 'pib',
  name: 'PIB (Main)',
  defaultEnabled: true,
  async fetchItems(): Promise<RawNewsItem[]> {
    const res = await fetch(PIB_RSS_URL, {
      headers: {
        'User-Agent': 'ShortlistNewsBot/1.0 (+https://shortlist.app)',
        Accept: 'application/rss+xml, application/xml, text/xml',
      },
    });
    if (!res.ok) {
      throw new Error(`PIB RSS HTTP ${res.status}`);
    }
    const xml = await res.text();
    return parsePibRssXml(xml);
  },
};
