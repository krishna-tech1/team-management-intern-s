import { Response } from 'express';

export const successResponse = (
  res: Response,
  data: any,
  message = 'Success',
  statusCode = 200
) => {
  return res.status(statusCode).json({ success: true, message, data });
};

export const errorResponse = (
  res: Response,
  message: string,
  statusCode = 400,
  code?: string
) => {
  let safeMessage = message;

  // In production or for 500 server errors, NEVER expose Prisma/SQL/Internal database errors!
  if (statusCode >= 500) {
    console.error('Server Internal Error (Status 500):', message);
    safeMessage = 'An unexpected server error occurred. Please try again shortly.';
  } else if (
    typeof message === 'string' &&
    (message.includes('prisma') ||
      message.includes('database') ||
      message.includes("Can't reach") ||
      message.includes('invocation') ||
      message.includes('SELECT ') ||
      message.includes('INSERT ') ||
      message.includes('UPDATE ') ||
      message.includes('DELETE ') ||
      message.includes('neon.tech') ||
      message.includes('postgres') ||
      message.includes('connection') ||
      message.includes('P100') ||
      message.includes('P200'))
  ) {
    console.error('Database/ORM Error Intercepted & Masked:', message);
    safeMessage = 'Unable to complete the request. Please try again.';
  }

  return res.status(statusCode).json({
    success: false,
    error: { message: safeMessage, code },
  });
};

export const paginatedResponse = (
  res: Response,
  data: any[],
  total: number,
  page: number,
  limit: number
) => {
  return res.status(200).json({
    success: true,
    data,
    pagination: {
      total,
      page,
      limit,
      totalPages: Math.ceil(total / limit),
    },
  });
};