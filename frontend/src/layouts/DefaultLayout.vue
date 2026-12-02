<template>
  <div class="app-shell">
    <header class="site-header">
      <div class="container header-inner">
        <router-link to="/" class="brand">
          <span class="brand-logo">🛒</span>
          <span class="brand-name">Ethio <b>Mall</b></span>
        </router-link>

        <nav class="main-nav">
          <router-link to="/" exact-active-class="active">Home</router-link>
          <router-link to="/products" active-class="active">Products</router-link>
        </nav>

        <div class="header-search">
          <el-input v-model="keyword" placeholder="Search products / brands" clearable @keyup.enter="onSearch">
            <template #append>
              <el-button @click="onSearch">Search</el-button>
            </template>
          </el-input>
        </div>

        <div class="header-actions">
          <router-link to="/cart" class="cart-btn">
            <el-badge :value="cart.count" :hidden="cart.count === 0" :max="99">
              <span class="cart-icon">🛍️</span>
            </el-badge>
            <span class="cart-text">Cart</span>
          </router-link>

          <el-dropdown v-if="auth.isLoggedIn" @command="onCommand">
            <span class="user-btn">👤 {{ auth.user.name }}</span>
            <template #dropdown>
              <el-dropdown-menu>
                <el-dropdown-item command="logout">Sign out</el-dropdown-item>
              </el-dropdown-menu>
            </template>
          </el-dropdown>
          <router-link v-else to="/login" class="login-link">Sign in</router-link>
        </div>
      </div>
    </header>

    <main class="site-main">
      <router-view />
    </main>

    <footer class="site-footer">
      <div class="container footer-inner">
        <div class="footer-brand">🛒 Ethio Mall</div>
        <div class="footer-links">
          <span>About Us</span>
          <span>Shipping &amp; Returns</span>
          <span>Contact Support</span>
        </div>
        <div class="footer-copy">© 2026 Ethio Mall · Demo project, products and prices are for illustration only</div>
      </div>
    </footer>
  </div>
</template>

<script setup>
import { ref } from 'vue';
import { useRouter } from 'vue-router';
import { useCartStore } from '../stores/cart.js';
import { useAuthStore } from '../stores/auth.js';

const router = useRouter();
const cart = useCartStore();
const auth = useAuthStore();
const keyword = ref('');

function onSearch() {
  router.push({ name: 'products', query: keyword.value ? { q: keyword.value } : {} });
}

function onCommand(cmd) {
  if (cmd === 'logout') auth.logout();
}
</script>

<style scoped>
.app-shell {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
}
.site-header {
  background: linear-gradient(90deg, var(--brand-green-dark), var(--brand-green));
  color: #fff;
  position: sticky;
  top: 0;
  z-index: 20;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.12);
}
.header-inner {
  display: flex;
  align-items: center;
  gap: 20px;
  height: 64px;
}
.brand {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 20px;
  color: #fff;
  white-space: nowrap;
}
.brand-logo {
  font-size: 24px;
}
.brand-name b {
  color: var(--brand-yellow);
}
.main-nav {
  display: flex;
  gap: 18px;
  font-size: 15px;
}
.main-nav a {
  color: rgba(255, 255, 255, 0.9);
  padding: 6px 2px;
  border-bottom: 2px solid transparent;
}
.main-nav a.active,
.main-nav a:hover {
  color: #fff;
  border-bottom-color: var(--brand-yellow);
}
.header-search {
  flex: 1;
  max-width: 420px;
}
.header-actions {
  display: flex;
  align-items: center;
  gap: 18px;
}
.cart-btn {
  display: flex;
  align-items: center;
  gap: 6px;
  color: #fff;
  font-size: 15px;
}
.cart-icon {
  font-size: 22px;
}
.user-btn,
.login-link {
  color: #fff;
  cursor: pointer;
  font-size: 14px;
}
.site-main {
  flex: 1;
  padding-bottom: 40px;
}
.site-footer {
  background: #0f172a;
  color: #cbd5e1;
  padding: 28px 0;
}
.footer-inner {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 10px;
}
.footer-brand {
  font-size: 18px;
  color: #fff;
}
.footer-links {
  display: flex;
  gap: 20px;
  font-size: 14px;
}
.footer-copy {
  font-size: 12px;
  color: #64748b;
}
@media (max-width: 860px) {
  .main-nav,
  .cart-text {
    display: none;
  }
  .header-inner {
    gap: 12px;
  }
}
</style>