
import { Router } from 'express';

import {
  addExpense,
  getExpenses
} from '../controllers/transactionController.js';

import {
  authenticateToken
} from '../middleware/authMiddleware.js';

const router = Router();

// جميع المسارات محمية باستخدام JWT

// Add Expense
router.post('/', authenticateToken, addExpense);

// Get Expenses
router.get('/', authenticateToken, getExpenses);

export default router;
