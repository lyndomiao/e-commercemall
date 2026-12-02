import http from './http.js';

export function login(payload) {
  return http.post('/auth/login', payload);
}