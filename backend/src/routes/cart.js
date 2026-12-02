import { Router } from 'express';
import { priceItems } from '../utils/pricing.js';

const router = Router();

router.post('/price', (req, res) => {
  const { items } = req.body || {};
  if (!Array.isArray(items)) return res.status(400).json({ message: 'items must be an array' });
  res.json(priceItems(items));
});

export default router;