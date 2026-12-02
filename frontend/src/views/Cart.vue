<template>
  <div class="container">
    <div class="page-title">Shopping Cart</div>

    <el-empty v-if="cart.isEmpty" description="Your cart is empty">
      <el-button type="primary" @click="$router.push('/products')">Go Shopping</el-button>
    </el-empty>

    <div v-else class="cart-layout">
      <div class="cart-list">
        <div v-for="it in cart.items" :key="it.id" class="cart-item">
          <img class="thumb" :src="it.image" :alt="it.name" @click="$router.push(`/products/${it.id}`)" />
          <div class="item-main">
            <div class="item-name" @click="$router.push(`/products/${it.id}`)">{{ it.name }}</div>
            <div class="item-price">{{ formatETB(it.price) }}</div>
          </div>
          <el-input-number :model-value="it.qty" :min="1" :max="it.stock" @change="(v) => cart.updateQty(it.id, v)" />
          <div class="line-total">{{ formatETB(it.price * it.qty) }}</div>
          <el-button text type="danger" @click="cart.remove(it.id)">Remove</el-button>
        </div>
      </div>

      <aside class="summary">
        <div class="summary-title">Order Summary</div>
        <div class="row"><span>Subtotal</span><span>{{ formatETB(summary.subtotal) }}</span></div>
        <div class="row"><span>VAT (15%)</span><span>{{ formatETB(summary.vat) }}</span></div>
        <div class="row"><span>Shipping</span><span>{{ summary.shipping === 0 ? 'Free' : formatETB(summary.shipping) }}</span></div>
        <el-divider />
        <div class="row total"><span>Total</span><span class="price">{{ formatETB(summary.total) }}</span></div>
        <el-button type="primary" size="large" class="checkout-btn" @click="$router.push('/checkout')">Proceed to Checkout</el-button>
        <el-button text class="continue-btn" @click="$router.push('/products')">Continue Shopping</el-button>
      </aside>
    </div>
  </div>
</template>

<script setup>
import { ref, watch, onMounted } from 'vue';
import { useCartStore } from '../stores/cart.js';
import { priceCart } from '../api/cart.api.js';
import { formatETB } from '../utils/format.js';

const cart = useCartStore();
const summary = ref({ subtotal: 0, vat: 0, shipping: 0, total: 0 });

async function refresh() {
  if (cart.isEmpty) {
    summary.value = { subtotal: 0, vat: 0, shipping: 0, total: 0 };
    return;
  }
  try {
    summary.value = await priceCart(cart.items.map((i) => ({ id: i.id, qty: i.qty })));
  } catch {
    const subtotal = cart.subtotal;
    const vat = Math.round(subtotal * 0.15 * 100) / 100;
    const shipping = subtotal >= 5000 ? 0 : 100;
    summary.value = { subtotal, vat, shipping, total: Math.round((subtotal + vat + shipping) * 100) / 100 };
  }
}

watch(
  () => cart.items.map((i) => `${i.id}:${i.qty}`).join(','),
  refresh
);

onMounted(refresh);
</script>

<style scoped>
.cart-layout {
  display: grid;
  grid-template-columns: 1fr 320px;
  gap: 24px;
  align-items: start;
}
.cart-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}
.cart-item {
  display: flex;
  align-items: center;
  gap: 16px;
  background: #fff;
  border: 1px solid #eef1f4;
  border-radius: 12px;
  padding: 14px;
}
.thumb {
  width: 84px;
  height: 84px;
  border-radius: 10px;
  object-fit: cover;
  cursor: pointer;
  background: #f5f7fa;
}
.item-main {
  flex: 1;
  min-width: 0;
}
.item-name {
  font-weight: 600;
  cursor: pointer;
  margin-bottom: 6px;
}
.item-name:hover {
  color: var(--brand-green);
}
.item-price {
  color: #6b7280;
  font-size: 14px;
}
.line-total {
  width: 130px;
  text-align: right;
  font-weight: 700;
  color: #e4393c;
}
.summary {
  background: #fff;
  border: 1px solid #eef1f4;
  border-radius: 12px;
  padding: 20px;
  position: sticky;
  top: 84px;
}
.summary-title {
  font-weight: 700;
  font-size: 17px;
  margin-bottom: 16px;
}
.row {
  display: flex;
  justify-content: space-between;
  padding: 7px 0;
  font-size: 14px;
  color: #374151;
}
.row.total {
  font-size: 16px;
  font-weight: 700;
}
.checkout-btn {
  width: 100%;
  margin-top: 16px;
}
.continue-btn {
  width: 100%;
  margin-top: 6px;
}
@media (max-width: 860px) {
  .cart-layout {
    grid-template-columns: 1fr;
  }
  .summary {
    position: static;
  }
}
</style>