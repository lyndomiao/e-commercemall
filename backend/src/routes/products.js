import { Router } from 'express';
import { products } from '../data/products.js';

const router = Router();

router.get('/', (req, res) => {
  const { category, q, sort, page = '1', pageSize = '12' } = req.query;
  let list = [...products];

  if (category && category !== 'all') {
    list = list.filter((p) => p.category === category);
  }

  if (q) {
    const kw = String(q).toLowerCase();
    list = list.filter(
      (p) =>
        p.name.toLowerCase().includes(kw) ||
        p.brand.toLowerCase().includes(kw) ||
        p.description.toLowerCase().includes(kw)
    );
  }

  if (sort === 'price_asc') list.sort((a, b) => a.price - b.price);
  else if (sort === 'price_desc') list.sort((a, b) => b.price - a.price);
  else if (sort === 'rating') list.sort((a, b) => b.rating - a.rating);

  const p = Math.max(1, parseInt(page, 10) || 1);
  const ps = Math.max(1, parseInt(pageSize, 10) || 12);
  const total = list.length;
  const items = list.slice((p - 1) * ps, p * ps);

  res.json({ items, total, page: p, pageSize: ps, totalPages: Math.max(1, Math.ceil(total / ps)) });
});

router.get('/:id', (req, res) => {
  const product = products.find((p) => p.id === req.params.id);
  if (!product) return res.status(404).json({ message: 'Product not found' });
  const related = products.filter((p) => p.category === product.category && p.id !== product.id).slice(0, 4);
  res.json({ ...product, related });
});

export default router;