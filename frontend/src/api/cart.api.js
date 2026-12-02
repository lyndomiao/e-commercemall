import http from './http.js';

export function priceCart(items) {
  return http.post('/cart/price', { items });
}