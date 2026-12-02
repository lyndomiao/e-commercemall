import http from './http.js';

export function fetchProducts(params = {}) {
  const qs = new URLSearchParams(
    Object.entries(params).filter(([, v]) => v !== undefined && v !== null && v !== '')
  ).toString();
  const query = qs ? `?${qs}` : '';
  return http.get(`/products${query}`);
}

export function fetchProduct(id) {
  return http.get(`/products/${id}`);
}

export function fetchCategories() {
  return http.get('/categories');
}