
import type { Request, Response } from 'express';
import { pool } from '../config/database.js';

// ==========================================
// Add Expense API
// ==========================================

export const addExpense = async (
  req: Request,
  res: Response
): Promise<void> => {
  try {
    // الحصول على المستخدم من JWT Middleware
    const userId = req.user?.id;

    if (!userId) {
      res.status(401).json({
        success: false,
        message: 'Unauthorized user.'
      });
      return;
    }

    // قراءة بيانات المصروف
    const {
      title,
      amount,
      category_id,
      transaction_date,
      notes
    } = req.body;

    // التحقق من البيانات المطلوبة
    if (
      typeof title !== 'string' ||
      !title.trim() ||
      title.trim().length > 150
    ) {
      res.status(400).json({
        success: false,
        message: 'Title is required and must not exceed 150 characters.'
      });
      return;
    }

    const expenseAmount = Number(amount);

    if (
      amount === undefined ||
      amount === null ||
      amount === '' ||
      !Number.isFinite(expenseAmount) ||
      expenseAmount <= 0 ||
      expenseAmount > 9999999999.99
    ) {
      res.status(400).json({
        success: false,
        message: 'Amount must be a valid positive number.'
      });
      return;
    }

    // التحقق من التاريخ
    if (
      typeof transaction_date !== 'string' ||
      !/^\d{4}-\d{2}-\d{2}$/.test(transaction_date)
    ) {
      res.status(400).json({
        success: false,
        message: 'Transaction date must use YYYY-MM-DD format.'
      });
      return;
    }

    const parsedDate = new Date(`${transaction_date}T00:00:00Z`);

    if (
      Number.isNaN(parsedDate.getTime()) ||
      parsedDate.toISOString().slice(0, 10) !== transaction_date
    ) {
      res.status(400).json({
        success: false,
        message: 'Invalid transaction date.'
      });
      return;
    }

    // التحقق من Category إذا تم إرسالها
    let categoryId: number | null = null;

    if (category_id !== undefined && category_id !== null) {
      const parsedCategoryId = Number(category_id);

      if (
        !Number.isSafeInteger(parsedCategoryId) ||
        parsedCategoryId <= 0
      ) {
        res.status(400).json({
          success: false,
          message: 'Invalid category ID.'
        });
        return;
      }

      const categoryResult = await pool.query(
        `SELECT id
         FROM categories
         WHERE id = $1
           AND type = 'expense'
           AND (user_id = $2 OR user_id IS NULL)`,
        [parsedCategoryId, userId]
      );

      if (categoryResult.rows.length === 0) {
        res.status(400).json({
          success: false,
          message: 'Expense category not found.'
        });
        return;
      }

      categoryId = parsedCategoryId;
    }

    // إدخال المصروف في قاعدة البيانات
    const result = await pool.query(
      `INSERT INTO transactions
       (user_id, category_id, title, amount, type,
        transaction_date, notes)
       VALUES ($1, $2, $3, $4, 'expense', $5, $6)
       RETURNING *`,
      [
        userId,
        categoryId,
        title.trim(),
        expenseAmount,
        transaction_date,
        typeof notes === 'string' && notes.trim()
          ? notes.trim()
          : null
      ]
    );

    res.status(201).json({
      success: true,
      message: 'Expense added successfully.',
      expense: result.rows[0]
    });

  } catch (error) {
    console.error('Add Expense Error:', error);

    res.status(500).json({
      success: false,
      message: 'Failed to add expense.'
    });
  }
};


// ==========================================
// Get Expenses API
// ==========================================

export const getExpenses = async (
  req: Request,
  res: Response
): Promise<void> => {
  try {
    // الحصول على المستخدم من JWT Middleware
    const userId = req.user?.id;

    if (!userId) {
      res.status(401).json({
        success: false,
        message: 'Unauthorized user.'
      });
      return;
    }

    // جلب مصروفات المستخدم فقط
    const result = await pool.query(
      `SELECT
         t.id,
         t.user_id,
         t.category_id,
         c.category_name,
         t.title,
         t.amount,
         t.type,
         t.transaction_date,
         t.notes,
         t.created_at
       FROM transactions t
       LEFT JOIN categories c ON t.category_id = c.id
       WHERE t.user_id = $1
         AND t.type = 'expense'
       ORDER BY t.transaction_date DESC, t.id DESC`,
      [userId]
    );

    res.status(200).json({
      success: true,
      count: result.rows.length,
      expenses: result.rows
    });

  } catch (error) {
    console.error('Get Expenses Error:', error);

    res.status(500).json({
      success: false,
      message: 'Failed to retrieve expenses.'
    });
  }
};
