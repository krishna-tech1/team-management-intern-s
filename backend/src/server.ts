import http from 'http';
import net from 'net';
import path from 'path';
import fs from 'fs';
import app from './app';
import { config } from './config/index';
import { logger } from './utils/logger';
import prisma from './config/prisma';
import { createSuperAdmin } from './modules/auth/createsuperadmin';

const server = http.createServer(app);
const port = config.port;

let embeddedPgInstance: any = null;

async function isPortOpen(portNum: number, host = '127.0.0.1'): Promise<boolean> {
  return new Promise((resolve) => {
    const socket = new net.Socket();
    socket.setTimeout(1000);
    socket.once('connect', () => {
      socket.destroy();
      resolve(true);
    });
    socket.once('timeout', () => {
      socket.destroy();
      resolve(false);
    });
    socket.once('error', () => {
      resolve(false);
    });
    socket.connect(portNum, host);
  });
}

async function ensureDatabaseRunning() {
  const isRunning = await isPortOpen(5432);
  if (isRunning) {
    logger.info('✅ PostgreSQL is reachable on port 5432');
    return;
  }

  logger.info('⚡ Port 5432 not reachable. Starting embedded PostgreSQL...');
  try {
    const EmbeddedPostgres = require('embedded-postgres').default;
    const dbDir = path.resolve(__dirname, '..', 'pgdata');
    embeddedPgInstance = new EmbeddedPostgres({
      databaseDir: dbDir,
      port: 5432,
      user: 'postgres',
      password: 'password',
      persistent: true,
    });

    if (!fs.existsSync(dbDir)) {
      logger.info('📦 Initialising local PostgreSQL database in pgdata...');
      await embeddedPgInstance.initialise();
    }

    await embeddedPgInstance.start();
    logger.info('✅ Embedded PostgreSQL running on port 5432');
  } catch (err: any) {
    logger.warn('⚠️ Could not start embedded PostgreSQL (skipping for cloud/remote database): ' + err.message);
  }
}

async function main() {
  try {
    await ensureDatabaseRunning();
    await prisma.$connect();

    await createSuperAdmin();

    logger.info('✅ Database connected');

    server.listen(port, () => {
      logger.info(`🚀 Server listening on http://localhost:${port}`);
    });

  } catch (error) {
    logger.error('❌ Database connection failed:', error);
    process.exit(1);
  }
}

main();

process.on('uncaughtException', (error) => {
  logger.error('Uncaught exception:', error);
  process.exit(1);
});

process.on('unhandledRejection', (reason) => {
  logger.error('Unhandled rejection:', reason);
  process.exit(1);
});

process.on('SIGTERM', async () => {
  await prisma.$disconnect();
  server.close();
  if (embeddedPgInstance) {
    await embeddedPgInstance.stop();
  }
  logger.info('Server closed');
});
