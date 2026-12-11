import 'dotenv/config';

export const ACCESS_TOKEN_EXPIRES_IN = 60 * 60; // 1h
export const REFRESH_TOKEN_EXPIRES_IN = 7 * 24 * 60 * 60; // 7d
export const DATABASE_URL = process.env.DATABASE_URL;
export const PORT = process.env.PORT;
export const ACCESS_TOKEN_SECRET_KEY = process.env
  .ACCESS_TOKEN_SECRET_KEY as string;
export const REFRESH_TOKEN_SECRET_KEY = process.env
  .REFRESH_TOKEN_SECRET_KEY as string;
