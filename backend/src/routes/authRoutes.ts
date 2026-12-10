
import { Router } from 'express';

import {
  register,
  login
} from '../controllers/authController.js';

import {
  authenticateToken
} from '../middleware/authMiddleware.js';

const router = Router();

// Register API
router.post('/register', register);

// Login API
router.post('/login', login);

// Protected Test API
router.get('/profile', authenticateToken, (req, res) => {
  res.status(200).json({
    success: true,
    message: 'Authentication successful!',
    user: req.user
  });
});

export default router;
