
import 'dotenv/config';
import express from 'express';
import cors from 'cors';

import { testDatabaseConnection } from './config/database.js';
import authRoutes from './routes/authRoutes.js';
import transactionRoutes from './routes/transactionRoutes.js';

// إنشاء تطبيق Express
const app = express();

// إعدادات السيرفر
const PORT = Number(process.env.PORT) || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Authentication Routes
app.use('/api/auth', authRoutes);

// Transaction Routes
app.use('/api/transactions', transactionRoutes);

// الصفحة الرئيسية لاختبار السيرفر
app.get('/', (_req, res) => {
  res.status(200).json({
    success: true,
    message: 'Smart Personal Finance API is running!',
  });
});

// فحص حالة السيرفر
app.get('/health', (_req, res) => {
  res.status(200).json({
    success: true,
    status: 'Healthy',
  });
});

// تشغيل السيرفر
const startServer = async (): Promise<void> => {
  await testDatabaseConnection();

  app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
  });
};

void startServer();
