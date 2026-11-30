import express, { Application, Request, Response } from 'express';
import cors from 'cors';
import { config } from './config/index';
import routes from './routes/index';
import { errorHandler } from './middleware/errorHandler';

const app: Application = express();

const allowedOrigins = [
  'http://localhost:5173',
  'http://localhost:3000',
  'http://localhost:4000',
  'http://localhost:5000',
].filter(Boolean);

app.use(cors({
  origin: (origin, callback) => {
    // Allow requests with no origin (e.g. mobile apps, curl)
    if (!origin || allowedOrigins.includes(origin) || origin.startsWith('http://localhost:') || origin.includes('vercel.app')) {
      callback(null, true);
    } else {
      callback(new Error('Not allowed by CORS'));
    }
  },
  credentials: true,
}));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.use('/api', routes);

app.get('/', (_req: Request, res: Response) => {
  res.status(200).send(`
    <!DOCTYPE html>
    <html lang="en">
      <head>
        <meta charset="UTF-8">
        <title>Traxa Backend API</title>
        <style>
          body { font-family: system-ui, -apple-system, sans-serif; display: flex; align-items: center; justify-content: center; height: 100vh; margin: 0; background: #0f172a; color: #f8fafc; text-align: center; }
          .card { background: #1e293b; padding: 2.5rem 3rem; border-radius: 1rem; box-shadow: 0 10px 25px rgba(0,0,0,0.3); border: 1px solid #334155; max-width: 480px; }
          h1 { color: #38bdf8; margin: 0.5rem 0 1rem; font-size: 1.75rem; }
          .badge { background: #166534; color: #4ade80; padding: 0.35rem 0.85rem; border-radius: 9999px; font-weight: 600; font-size: 0.875rem; display: inline-block; }
          p { color: #94a3b8; font-size: 1rem; line-height: 1.6; margin: 0.5rem 0; }
          code { background: #0f172a; padding: 0.2rem 0.5rem; border-radius: 0.25rem; color: #f59e0b; font-size: 0.9rem; }
        </style>
      </head>
      <body>
        <div class="card">
          <div class="badge">● Server Active</div>
          <h1>Traxa Backend API</h1>
          <p>The backend server is running successfully in the cloud.</p>
          <p>API Endpoint: <code>/api</code> | Health Check: <code>/health</code></p>
        </div>
      </body>
    </html>
  `);
});

app.get('/health', (_req: Request, res: Response) => {
  res.status(200).json({
    status: config.missingEnvVars.length === 0 ? 'ok' : 'degraded',
    environment: config.nodeEnv,
    missingEnvVars: config.missingEnvVars
  });
});

app.use((_req: Request, res: Response) => {
  res.status(404).json({ message: 'Not Found' });
});

app.use(errorHandler);

export default app;
