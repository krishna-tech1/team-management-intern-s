import { Request, Response, NextFunction } from 'express';

export function errorHandler(
  error: unknown,
  _req: Request,
  res: Response,
  _next: NextFunction
): void {
  console.error('Unhandled Server Error:', error);

  const statusCode =
    error instanceof Error && (error as any).statusCode ? (error as any).statusCode : 500;

  let message = 'An unexpected error occurred. Please try again later.';
  if (statusCode < 500 && error instanceof Error) {
    message = error.message;
  }

  res.status(statusCode).json({
    error: {
      message,
      statusCode,
    },
  });
}
