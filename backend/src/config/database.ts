
import 'dotenv/config';
import { Pool } from 'pg';

// إعداد الاتصال بقاعدة PostgreSQL على Aiven
export const pool = new Pool({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,

  ssl: {
    rejectUnauthorized: false,
  },

  max: 10,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 10000,
});

// متابعة أخطاء الاتصال
pool.on('error', (error) => {
  console.error('Unexpected database error:', error);
});

// اختبار الاتصال
export const testDatabaseConnection = async (): Promise<void> => {
  try {
    const result = await pool.query('SELECT NOW()');

    console.log('Database connected successfully!');
    console.log('Database time:', result.rows[0].now);
  } catch (error) {
    console.error('Database connection failed:', error);
  }
};
