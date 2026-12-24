import { handleAdminRequest } from './admin/page.ts';
import { runPipeline } from './cron/pipeline.ts';
import { handleApiRequest } from './routes/api.ts';
import type { Env } from './types.ts';

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    if (url.pathname.startsWith('/admin')) {
      return handleAdminRequest(request, env);
    }
    if (url.pathname.startsWith('/api')) {
      return handleApiRequest(request, env);
    }
    return new Response('Shortlist API', { status: 200 });
  },

  async scheduled(_event: ScheduledEvent, env: Env, ctx: ExecutionContext): Promise<void> {
    ctx.waitUntil(runPipeline(env));
  },
};
