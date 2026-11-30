const EmbeddedPostgres = require('embedded-postgres').default;
const path = require('path');
const fs = require('fs');

const dbDir = path.resolve(__dirname, 'pgdata');
const pg = new EmbeddedPostgres({
  databaseDir: dbDir,
  port: 5432,
  user: 'postgres',
  password: 'password',
  persistent: true,
});

async function start() {
  if (!fs.existsSync(dbDir)) {
    console.log('📦 Initialising local PostgreSQL database in backend/pgdata...');
    await pg.initialise();
  }

  console.log('🚀 Starting local PostgreSQL database on port 5432...');
  await pg.start();
  console.log('✅ Local PostgreSQL is running on localhost:5432');

  // Keep process alive
  process.on('SIGINT', async () => {
    console.log('\n🛑 Stopping PostgreSQL...');
    await pg.stop();
    process.exit(0);
  });

  process.on('SIGTERM', async () => {
    console.log('\n🛑 Stopping PostgreSQL...');
    await pg.stop();
    process.exit(0);
  });
}

start().catch(err => {
  console.error('Failed to start embedded PostgreSQL:', err);
  process.exit(1);
});
