<template>
  <div class="container" v-loading="loading">
    <template v-if="product">
      <el-breadcrumb separator="/" class="crumb">
        <el-breadcrumb-item :to="{ path: '/' }">Home</el-breadcrumb-item>
        <el-breadcrumb-item :to="{ path: '/products' }">All Products</el-breadcrumb-item>
        <el-breadcrumb-item>{{ product.name }}</el-breadcrumb-item>
      </el-breadcrumb>

      <div class="detail">
        <div class="gallery">
          <img :src="product.image" :alt="product.name" />
        </div>
        <div class="detail-info">
          <h1>{{ product.name }}</h1>
          <div class="meta">
            <span class="brand-tag">{{ product.brand }}</span>
            <span class="rating">⭐ {{ product.rating }} / 5</span>
          </div>
          <div class="price-box">
            <span class="price big">{{ formatETB(product.price) }}</span>
            <span v-if="product.oldPrice" class="price-old">{{ formatETB(product.oldPrice) }}</span>
          </div>
          <p class="desc">{{ product.description }}</p>
          <div class="stock">
            In Stock: <b :class="{ low: product.stock < 10 }">{{ product.stock }} units</b>
          </div>
          <div class="buy-row">
            <el-input-number v-model="qty" :min="1" :max="Math.max(1, product.stock)" />
            <el-button type="primary" size="large" :disabled="product.stock <= 0" @click="add">Add to Cart</el-button>
            <el-button size="large" :disabled="product.stock <= 0" @click="buyNow">Buy Now</el-button>
          </div>
        </div>
      </div>

      <section v-if="product.related && product.related.length">
        <div class="section-title">You May Also Like</div>
        <div class="product-grid">
          <ProductCard v-for="p in product.related" :key="p.id" :product="p" />
        </div>
      </section>
    </template>
  </div>
</template>

<script setup>
import { ref, watch, onMounted } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { ElMessage } from 'element-plus';
import ProductCard from '../components/ProductCard.vue';
import { fetchProduct } from '../api/products.api.js';
import { useCartStore } from '../stores/cart.js';
import { formatETB } from '../utils/format.js';

const route = useRoute();
const router = useRouter();
const cart = useCartStore();

const product = ref(null);
const qty = ref(1);
const loading = ref(false);

async function load() {
  loading.value = true;
  try {
    product.value = await fetchProduct(route.params.id);
    qty.value = 1;
  } catch (e) {
    ElMessage.error(e.message);
    router.push('/products');
  } finally {
    loading.value = false;
  }
}

function add() {
  if (!product.value) return;
  cart.add(product.value, qty.value);
  ElMessage.success('Added to cart');
}

function buyNow() {
  add();
  router.push('/cart');
}

watch(
  () => route.params.id,
  (id) => {
    if (id) load();
  }
);

onMounted(load);
</script>

<style scoped>
.crumb {
  margin: 20px 0;
}
.detail {
  display: grid;
  grid-template-columns: 460px 1fr;
  gap: 36px;
  background: #fff;
  border: 1px solid #eef1f4;
  border-radius: 14px;
  padding: 24px;
}
.gallery img {
  width: 100%;
  aspect-ratio: 1 / 1;
  object-fit: cover;
  border-radius: 12px;
  background: #f5f7fa;
}
.detail-info h1 {
  font-size: 26px;
  margin: 0 0 12px;
}
.meta {
  display: flex;
  gap: 14px;
  align-items: center;
  margin-bottom: 16px;
}
.brand-tag {
  background: var(--brand-green-light);
  color: var(--brand-green-dark);
  padding: 3px 10px;
  border-radius: 20px;
  font-size: 13px;
  font-weight: 600;
}
.rating {
  color: #f59e0b;
  font-size: 14px;
}
.price-box {
  background: #fff7f7;
  border-radius: 10px;
  padding: 16px;
  margin-bottom: 16px;
}
.price.big {
  font-size: 30px;
}
.desc {
  color: #4b5563;
  line-height: 1.8;
  margin-bottom: 16px;
}
.stock {
  margin-bottom: 20px;
  color: #374151;
}
.stock .low {
  color: #e4393c;
}
.buy-row {
  display: flex;
  gap: 12px;
  align-items: center;
}
@media (max-width: 860px) {
  .detail {
    grid-template-columns: 1fr;
    gap: 20px;
  }
}
</style>