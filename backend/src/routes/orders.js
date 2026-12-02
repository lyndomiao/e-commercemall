import { Router } from 'express';
import crypto from 'crypto';
import { priceItems, findProduct } from '../utils/pricing.js';

const router = Router();

const orders = new Map();

router.post('/', (req, res) => {
  const { items, customer, paymentMethod } = req.body || {};

  if (!Array.isArray(items) || items.length === 0) {
    return res.status(400).json({ message: 'Cart is empty' });
  }
  if (!customer || !customer.name || !customer.phone || !customer.address) {
    return res.status(400).json({ message: 'Recipient name, phone and address are required' });
  }

  for (const it of items) {
    const product = findProduct(it.id);
    if (!product) return res.status(400).json({ message: `Product not found: ${it.id}` });
    const qty = Math.max(1, parseInt(it.qty, 10) || 1);
    if (qty > product.stock) {
      return res.status(409).json({ message: `Insufficient stock for ${product.name}` });
    }
  }

  const priced = priceItems(items);

  for (const line of priced.items) {
    const product = findProduct(line.id);
    if (product) product.stock -= line.qty;
  }

  const order = {
    id: 'ORD-' + crypto.randomBytes(4).toString('hex').toUpperCase(),
    items: priced.items,
    subtotal: priced.subtotal,
    vat: priced.vat,
    shipping: priced.shipping,
    total: priced.total,
    customer,
    paymentMethod: paymentMethod || 'cash_on_delivery',
    status: 'PENDING',
    createdAt: new Date().toISOString()
  };

  orders.set(order.id, order);
  res.status(201).json(order);
});

router.get('/:id', (req, res) => {
  const order = orders.get(req.params.id);
  if (!order) return res.status(404).json({ message: 'Order not found' });
  res.json(order);
});

export default router;