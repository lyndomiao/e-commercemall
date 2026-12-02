import { defineStore } from 'pinia';

const STORAGE_KEY = 'mall_cart_v1';

function load() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    return raw ? JSON.parse(raw) : [];
  } catch {
    return [];
  }
}

export const useCartStore = defineStore('cart', {
  state: () => ({ items: load() }),
  getters: {
    count: (s) => s.items.reduce((n, i) => n + i.qty, 0),
    subtotal: (s) => s.items.reduce((n, i) => n + i.price * i.qty, 0),
    isEmpty: (s) => s.items.length === 0
  },
  actions: {
    add(product, qty = 1) {
      const max = product.stock ?? 99;
      const exist = this.items.find((i) => i.id === product.id);
      if (exist) {
        exist.qty = Math.min(exist.qty + qty, max);
      } else {
        this.items.push({
          id: product.id,
          name: product.name,
          price: product.price,
          image: product.image,
          stock: max,
          qty: Math.min(qty, max)
        });
      }
      this.persist();
    },
    updateQty(id, qty) {
      const it = this.items.find((i) => i.id === id);
      if (it) {
        it.qty = Math.max(1, Math.min(qty, it.stock));
        this.persist();
      }
    },
    remove(id) {
      this.items = this.items.filter((i) => i.id !== id);
      this.persist();
    },
    clear() {
      this.items = [];
      this.persist();
    },
    persist() {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(this.items));
    }
  }
});