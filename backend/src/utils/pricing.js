import { products } from '../data/products.js';

export const VAT_RATE = 0.15;
export const FREE_SHIPPING_THRESHOLD = 5000;
export const SHIPPING_FEE = 100;

const round = (n) => Math.round(n * 100) / 100;

export function findProduct(id) {
  return products.find((p) => p.id === id);
}

export function priceItems(items = []) {
  const lineItems = [];
  let subtotal = 0;

  for (const it of items) {
    const product = findProduct(it.id);
    if (!product) continue;
    const qty = Math.max(1, parseInt(it.qty, 10) || 1);
    const lineTotal = product.price * qty;
    subtotal += lineTotal;
    lineItems.push({
      id: product.id,
      name: product.name,
      price: product.price,
      image: product.image,
      qty,
      lineTotal: round(lineTotal),
      stock: product.stock
    });
  }

  const shipping = lineItems.length === 0 ? 0 : subtotal >= FREE_SHIPPING_THRESHOLD ? 0 : SHIPPING_FEE;
  const vat = round(subtotal * VAT_RATE);
  const total = round(subtotal + vat + shipping);

  return { items: lineItems, subtotal: round(subtotal), vat, shipping, total };
}