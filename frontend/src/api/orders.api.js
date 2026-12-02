import http from './http.js';

export function createOrder(payload) {
  return http.post('/orders', payload);
}

export function fetchOrder(id) {
  return http.get(`/orders/${id}`);
}