import { defineStore } from 'pinia';
import { login as loginApi } from '../api/auth.api.js';

const STORAGE_KEY = 'mall_auth_v1';

function load() {
  try {
    return JSON.parse(localStorage.getItem(STORAGE_KEY)) || { token: '', user: null };
  } catch {
    return { token: '', user: null };
  }
}

export const useAuthStore = defineStore('auth', {
  state: () => load(),
  getters: {
    isLoggedIn: (s) => !!s.token
  },
  actions: {
    async login(email, password) {
      const data = await loginApi({ email, password });
      this.token = data.token;
      this.user = data.user;
      this.persist();
      return data.user;
    },
    logout() {
      this.token = '';
      this.user = null;
      localStorage.removeItem(STORAGE_KEY);
    },
    persist() {
      localStorage.setItem(STORAGE_KEY, JSON.stringify({ token: this.token, user: this.user }));
    }
  }
});