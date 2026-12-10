
import type { Request, Response, NextFunction } from 'express';
import jwt, { type JwtPayload } from 'jsonwebtoken';

// إضافة معلومات المستخدم إلى Request
declare global {
  namespace Express {
    interface Request {
      user?: {
        id: string;
        email?: string;
      };
    }
  }
}

// Authentication Middleware
export const authenticateToken = (
  req: Request,
  res: Response,
  next: NextFunction
): void => {
  try {
    // قراءة Authorization Header
    const authHeader = req.headers.authorization;

    // التأكد من وجود Bearer Token
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      res.status(401).json({
        success: false,
        message: 'Access denied. Token is required.'
      });
      return;
    }

    // استخراج Token
   const token = authHeader.split(' ')[1];

if (!token) {
  res.status(401).json({
    success: false,
    message: 'Token is missing.'
  });
  return;
}

    // التأكد من وجود JWT_SECRET
    const jwtSecret = process.env.JWT_SECRET;

    if (!jwtSecret) {
      res.status(500).json({
        success: false,
        message: 'JWT_SECRET is not configured.'
      });
      return;
    }

    // التحقق من صحة Token
    const decoded = jwt.verify(token, jwtSecret);

    if (typeof decoded === 'string') {
      res.status(401).json({
        success: false,
        message: 'Invalid token payload.'
      });
      return;
    }

    const payload = decoded as JwtPayload;

    // استخراج معرف المستخدم
    const userId = payload.id ?? payload.userId ?? payload.sub;

    if (userId === undefined || userId === null) {
      res.status(401).json({
        success: false,
        message: 'Invalid token payload.'
      });
      return;
    }

    // حفظ بيانات المستخدم داخل Request
    req.user = {
      id: String(userId),
      email: typeof payload.email === 'string'
        ? payload.email
        : undefined
    };

    // السماح بمتابعة الطلب
    next();

  } catch (error) {
    res.status(401).json({
      success: false,
      message: 'Invalid or expired token.'
    });
  }
};
