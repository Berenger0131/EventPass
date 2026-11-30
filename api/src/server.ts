// Server entry point: connects MongoDB, creates the HTTP app, and listens on all local interfaces.
import { createApp } from './app.js';
import { connectDatabase } from './config/database.js';
import { env } from './config/env.js';

async function main() {
  await connectDatabase();
  const app = createApp();
  app.listen(env.PORT, '0.0.0.0', () => {
    console.log(`EventPass API running on 0.0.0.0:${env.PORT} [${env.NODE_ENV}]`);
  });
}

main().catch((err) => {
  console.error('Fatal error starting server:', err);
  process.exit(1);
});
