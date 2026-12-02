<template>
  <div class="container">
    <div v-if="order" class="success-card">
      <div class="success-icon">✓</div>
      <h1>Order Placed!</h1>
      <p class="muted">Thank you for your purchase. We will arrange shipping as soon as possible.</p>
      <div class="order-no">Order No.: <b>{{ order.id }}</b></div>

      <div class="info-grid">
        <div class="info-block">
          <div class="block-title">Shipping To</div>
          <p>{{ order.customer.name }} · {{ order.customer.phone }}</p>
          <p>{{ order.customer.city }} {{ order.customer.address }}</p>
        </div>
        <div class="info-block">
          <div class="block-title">Payment</div>
          <p>{{ paymentText }}</p>
          <p>Status: {{ statusText }}</p>
        </div>
      </div>

      <div class="items">
        <div v-for="it in order.items" :key="it.id" class="order-item">
          <img :src="it.image" class="thumb" :alt="it.name" />
          <span class="item-name">{{ it.name }}</span>
          <span class="muted">× {{ it.qty }}</span>
          <span class="item-line">{{ formatETB(it.lineTotal) }}</span>
        </div>
      </div>

      <div class="totals">
        <div class="row"><span>Subtotal</span><span>{{ formatETB(order.subtotal) }}</span></div>
        <div class="row"><span>VAT</span><span>{{ formatETB(order.vat) }}</span></div>
        <div class="row"><span>Shipping</span><span>{{ order.shipping === 0 ? 'Free' : formatETB(order.shipping) }}</span></div>
        <div class="row total"><span>Paid</span><span class="price">{{ formatETB(order.total) }}</span></div>
      </div>

      <div class="actions">
        <el-button type="primary" size="large" @click="$router.push('/products')">Continue Shopping</el-button>
        <el-button size="large" @click="$router.push('/')">Back to Home</el-button>
      </div>
    </div>

    <el-empty v-else-if="!loading" description="Order not found">
      <el-button type="primary" @click="$router.push('/')">Back to Home</el-button>
    </el-empty>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';
import { useRoute } from 'vue-router';
import { fetchOrder } from '../api/orders.api.js';
import { formatETB } from '../utils/format.js';

const route = useRoute();
const order = ref(null);
const loading = ref(true);

const statusText = computed(() => {
  const map = { PENDING: 'Pending', SHIPPED: 'Shipped', COMPLETED: 'Completed', CANCELLED: 'Cancelled' };
  return map[order.value?.status] || order.value?.status;
});

const paymentText = computed(() =>
  order.value?.paymentMethod === 'telebirr' ? 'Telebirr Mobile Payment' : 'Cash on Delivery'
);

onMounted(async () => {
  try {
    order.value = await fetchOrder(route.params.id);
  } catch {
    order.value = null;
  } finally {
    loading.value = false;
  }
});
</script>

<style scoped>
.success-card {
  max-width: 720px;
  margin: 40px auto;
  background: #fff;
  border: 1px solid #eef1f4;
  border-radius: 16px;
  padding: 40px;
  text-align: center;
}
.success-icon {
  width: 72px;
  height: 72px;
  line-height: 72px;
  border-radius: 50%;
  background: var(--brand-green);
  color: #fff;
  font-size: 40px;
  margin: 0 auto 16px;
}
.success-card h1 {
  margin: 0 0 8px;
}
.order-no {
  margin: 16px 0 24px;
  font-size: 15px;
}
.info-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 16px;
  text-align: left;
  margin-bottom: 24px;
}
.info-block {
  background: #f8faf9;
  border-radius: 12px;
  padding: 16px;
}
.block-title {
  font-weight: 700;
  margin-bottom: 8px;
  color: var(--brand-green-dark);
}
.info-block p {
  margin: 4px 0;
  color: #4b5563;
  font-size: 14px;
}
.items {
  border-top: 1px solid #eef1f4;
  border-bottom: 1px solid #eef1f4;
  padding: 8px 0;
  margin-bottom: 20px;
}
.order-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 8px 0;
  text-align: left;
}
.thumb {
  width: 52px;
  height: 52px;
  border-radius: 8px;
  object-fit: cover;
  background: #f5f7fa;
}
.item-name {
  flex: 1;
  font-weight: 600;
}
.item-line {
  font-weight: 700;
  color: #e4393c;
}
.totals {
  text-align: left;
  max-width: 320px;
  margin-left: auto;
}
.row {
  display: flex;
  justify-content: space-between;
  padding: 5px 0;
  font-size: 14px;
  color: #374151;
}
.row.total {
  font-size: 16px;
  font-weight: 700;
  padding-top: 8px;
}
.actions {
  display: flex;
  justify-content: center;
  gap: 12px;
  margin-top: 24px;
}
@media (max-width: 560px) {
  .success-card {
    padding: 24px;
  }
  .info-grid {
    grid-template-columns: 1fr;
  }
}
</style>