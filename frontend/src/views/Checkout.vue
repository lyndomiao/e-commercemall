<template>
  <div class="container">
    <div class="page-title">Checkout</div>

    <el-empty v-if="cart.isEmpty" description="Your cart is empty">
      <el-button type="primary" @click="$router.push('/products')">Go Shopping</el-button>
    </el-empty>

    <div v-else class="checkout-layout">
      <div class="form-panel">
        <div class="panel-title">Shipping Information</div>
        <el-form ref="formRef" :model="form" :rules="rules" label-width="120px">
          <el-form-item label="Recipient" prop="name">
            <el-input v-model="form.name" placeholder="Full name" />
          </el-form-item>
          <el-form-item label="Phone" prop="phone">
            <el-input v-model="form.phone" placeholder="Phone number" />
          </el-form-item>
          <el-form-item label="Email" prop="email">
            <el-input v-model="form.email" placeholder="Optional" />
          </el-form-item>
          <el-form-item label="City" prop="city">
            <el-input v-model="form.city" placeholder="e.g. Addis Ababa" />
          </el-form-item>
          <el-form-item label="Address" prop="address">
            <el-input v-model="form.address" type="textarea" :rows="3" placeholder="Street, house number, etc." />
          </el-form-item>
        </el-form>

        <div class="panel-title">Payment Method</div>
        <el-radio-group v-model="form.paymentMethod">
          <el-radio value="cash_on_delivery" border>Cash on Delivery</el-radio>
          <el-radio value="telebirr" border>Telebirr Mobile Payment</el-radio>
        </el-radio-group>
      </div>

      <aside class="summary">
        <div class="summary-title">Order Items</div>
        <div v-for="it in cart.items" :key="it.id" class="mini-item">
          <span class="mini-name">{{ it.name }} × {{ it.qty }}</span>
          <span>{{ formatETB(it.price * it.qty) }}</span>
        </div>
        <el-divider />
        <div class="row"><span>Subtotal</span><span>{{ formatETB(totals.subtotal) }}</span></div>
        <div class="row"><span>VAT (15%)</span><span>{{ formatETB(totals.vat) }}</span></div>
        <div class="row"><span>Shipping</span><span>{{ totals.shipping === 0 ? 'Free' : formatETB(totals.shipping) }}</span></div>
        <el-divider />
        <div class="row total"><span>Total</span><span class="price">{{ formatETB(totals.total) }}</span></div>
        <el-button type="primary" size="large" class="submit-btn" :loading="submitting" @click="submit">Place Order</el-button>
      </aside>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';
import { useRouter } from 'vue-router';
import { ElMessage } from 'element-plus';
import { useCartStore } from '../stores/cart.js';
import { useAuthStore } from '../stores/auth.js';
import { createOrder } from '../api/orders.api.js';
import { formatETB } from '../utils/format.js';

const cart = useCartStore();
const auth = useAuthStore();
const router = useRouter();

const formRef = ref();
const submitting = ref(false);
const form = ref({ name: '', phone: '', email: '', city: '', address: '', paymentMethod: 'cash_on_delivery' });

const rules = {
  name: [{ required: true, message: 'Please enter the recipient name', trigger: 'blur' }],
  phone: [
    { required: true, message: 'Please enter the phone number', trigger: 'blur' },
    { pattern: /^[0-9+\-\s]{7,20}$/, message: 'Invalid phone number', trigger: 'blur' }
  ],
  city: [{ required: true, message: 'Please enter the city', trigger: 'blur' }],
  address: [{ required: true, message: 'Please enter the address', trigger: 'blur' }]
};

const totals = computed(() => {
  const subtotal = cart.subtotal;
  const vat = Math.round(subtotal * 0.15 * 100) / 100;
  const shipping = subtotal >= 5000 ? 0 : 100;
  return { subtotal, vat, shipping, total: Math.round((subtotal + vat + shipping) * 100) / 100 };
});

onMounted(() => {
  if (auth.isLoggedIn && auth.user) {
    form.value.name = auth.user.name || '';
    form.value.phone = auth.user.phone || '';
    form.value.email = auth.user.email || '';
    form.value.address = auth.user.address || '';
  }
});

async function submit() {
  if (cart.isEmpty) {
    ElMessage.warning('Your cart is empty');
    return;
  }
  const valid = await formRef.value.validate().catch(() => false);
  if (!valid) return;

  submitting.value = true;
  try {
    const order = await createOrder({
      items: cart.items.map((i) => ({ id: i.id, qty: i.qty })),
      customer: {
        name: form.value.name,
        phone: form.value.phone,
        email: form.value.email,
        city: form.value.city,
        address: form.value.address
      },
      paymentMethod: form.value.paymentMethod
    });
    cart.clear();
    router.push({ name: 'order-success', params: { id: order.id } });
  } catch (e) {
    ElMessage.error(e.message);
  } finally {
    submitting.value = false;
  }
}
</script>

<style scoped>
.checkout-layout {
  display: grid;
  grid-template-columns: 1fr 340px;
  gap: 24px;
  align-items: start;
}
.form-panel {
  background: #fff;
  border: 1px solid #eef1f4;
  border-radius: 12px;
  padding: 24px;
}
.panel-title {
  font-weight: 700;
  font-size: 17px;
  margin: 0 0 16px;
}
.panel-title:not(:first-child) {
  margin-top: 24px;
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
  margin-bottom: 12px;
}
.mini-item {
  display: flex;
  justify-content: space-between;
  font-size: 13px;
  color: #4b5563;
  padding: 4px 0;
  gap: 12px;
}
.mini-name {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.row {
  display: flex;
  justify-content: space-between;
  padding: 6px 0;
  font-size: 14px;
  color: #374151;
}
.row.total {
  font-size: 16px;
  font-weight: 700;
}
.submit-btn {
  width: 100%;
  margin-top: 16px;
}
@media (max-width: 860px) {
  .checkout-layout {
    grid-template-columns: 1fr;
  }
  .summary {
    position: static;
  }
}
</style>