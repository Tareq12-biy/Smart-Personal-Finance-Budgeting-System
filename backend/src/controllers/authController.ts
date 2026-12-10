
import type { Request, Response } from 'express';
import { pool } from '../config/database.js';
import { hash, compare } from 'bcryptjs';
import jwt from 'jsonwebtoken';

// ==========================================
// REGISTER CONTROLLER
// ==========================================

export const register = async (
  req: Request,
  res: Response
): Promise<void> => {
  try {
    const { full_name, email, password, currency } = req.body;

    // Validate required fields
    if (!full_name || !email || !password) {
      res.status(400).json({
        success: false,
        message: 'Full name, email and password are required',
      });
      return;
    }

    // Validate full name
    if (typeof full_name !== 'string' || full_name.trim().length < 2) {
      res.status(400).json({
        success: false,
        message: 'Full name must contain at least 2 characters',
      });
      return;
    }

    // Validate email
    const normalizedEmail =
      typeof email === 'string' ? email.trim().toLowerCase() : '';

    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

    if (!emailRegex.test(normalizedEmail)) {
      res.status(400).json({
        success: false,
        message: 'Please enter a valid email address',
      });
      return;
    }

    // Validate password
    if (typeof password !== 'string' || password.length < 8) {
      res.status(400).json({
        success: false,
        message: 'Password must be at least 8 characters',
      });
      return;
    }

    // Validate currency
    const userCurrency =
      typeof currency === 'string' && currency.trim()
        ? currency.trim().toUpperCase()
        : 'PKR';

    if (!/^[A-Z]{3}$/.test(userCurrency)) {
      res.status(400).json({
        success: false,
        message: 'Currency must be a valid 3-letter code',
      });
      return;
    }

    // Hash password
    const passwordHash = await hash(password, 12);

    // Insert user into database
    const result = await pool.query(
      `INSERT INTO users
       (full_name, email, password_hash, currency)
       VALUES ($1, $2, $3, $4)
       RETURNING id, full_name, email, currency, created_at`,
      [
        full_name.trim(),
        normalizedEmail,
        passwordHash,
        userCurrency,
      ]
    );

    const user = result.rows[0];

    // Check JWT Secret
    const jwtSecret = process.env.JWT_SECRET;

    if (!jwtSecret) {
      throw new Error('JWT_SECRET is not configured');
    }

    // Generate JWT Token
    const token = jwt.sign(
      { userId: user.id },
      jwtSecret,
      { expiresIn: '7d' }
    );

    res.status(201).json({
      success: true,
      message: 'User registered successfully',
      token,
      user,
    });

  } catch (error: unknown) {
    console.error('Register Error:', error);

    if (
      typeof error === 'object' &&
      error !== null &&
      'code' in error &&
      error.code === '23505'
    ) {
      res.status(409).json({
        success: false,
        message: 'Email is already registered',
      });
      return;
    }

    res.status(500).json({
      success: false,
      message: 'Internal server error',
    });
  }
};


// ==========================================
// LOGIN CONTROLLER
// ==========================================

export const login = async (
  req: Request,
  res: Response
): Promise<void> => {
  try {
    const { email, password } = req.body;

    // Validate required fields
    if (!email || !password) {
      res.status(400).json({
        success: false,
        message: 'Email and password are required',
      });
      return;
    }

    // Validate email format
    const normalizedEmail =
      typeof email === 'string' ? email.trim().toLowerCase() : '';

    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

    if (!emailRegex.test(normalizedEmail)) {
      res.status(400).json({
        success: false,
        message: 'Please enter a valid email address',
      });
      return;
    }

    if (typeof password !== 'string' || !password) {
      res.status(400).json({
        success: false,
        message: 'Password is required',
      });
      return;
    }

    // Find user in database
    const result = await pool.query(
      `SELECT id, full_name, email, password_hash,
              currency, created_at
       FROM users
       WHERE email = $1`,
      [normalizedEmail]
    );

    if (result.rows.length === 0) {
      res.status(401).json({
        success: false,
        message: 'Invalid email or password',
      });
      return;
    }

    const user = result.rows[0];

    // Compare password with stored hash
    const isPasswordValid = await compare(
      password,
      user.password_hash
    );

    if (!isPasswordValid) {
      res.status(401).json({
        success: false,
        message: 'Invalid email or password',
      });
      return;
    }

    // Check JWT Secret
    const jwtSecret = process.env.JWT_SECRET;

    if (!jwtSecret) {
      throw new Error('JWT_SECRET is not configured');
    }

    // Generate JWT Token
    const token = jwt.sign(
      { userId: user.id },
      jwtSecret,
      { expiresIn: '7d' }
    );

    // Remove password hash from response
    const {
      password_hash,
      ...safeUser
    } = user;

    res.status(200).json({
      success: true,
      message: 'Login successful',
      token,
      user: safeUser,
    });

  } catch (error: unknown) {
    console.error('Login Error:', error);

    res.status(500).json({
      success: false,
      message: 'Internal server error',
    });
  }
};
