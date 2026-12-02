<template>
  <div class="product-card" @click="goDetail">
    <div class="thumb">
      <img :src="product.image" :alt="product.name" loading="lazy" />
      <span v-if="discount" class="discount-tag">{{ discount }}% OFF</span>
    </div>
    <div class="info">
      <div class="name" :title="product.name">{{ product.name }}</div>
      <div class="brand">{{ product.brand }}</div>
      <div class="rating">⭐ {{ product.rating }}</div>
      <div class="price-row">
        <span class="price">{{ formatETB(product.price) }}</span>
        <span v-if="product.oldPrice" class="price-old">{{ formatETB(product.oldPrice) }}</span>
      </div>
      <el-button type="primary" class="add-btn" :disabled="product.stock <= 0" @click.stop="addToCart">
        {{ product.stock > 0 ? 'Add to Cart' : 'Out of Stock' }}
      </el-button>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue';

import { useRouter } from 'vue-router';
import { ElMessage } from 'element-plus';
import { useCartStore } from '../stores/cart.js';
import { formatETB } from '../utils/format.js';

const props = defineProps({
  product: { type: Object, required: true }
});

const router = useRouter();
const cart = useCartStore();

const discount = computed(() =>
  props.product.oldPrice && props.product.oldPrice > props.product.price
    ? Math.round((1 - props.product.price / props.product.oldPrice) * 100)
    : 0
);

function goDetail() {
  router.push({ name: 'product-detail', params: { id: props.product.id } });
}

function addToCart() {
  cart.add(props.product, 1);
  ElMessage.success('Added to cart');

}
</script>

<style scoped>
.product-card {
  background: #fff;
  border-radius: 12px;
  overflow: hidden;
  cursor: pointer;
  transition: transform 0.15s, box-shadow 0.15s;
  display: flex;
  flex-direction: column;
  border: 1px solid #eef1f4;
}
.product-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 10px 24px rgba(18, 164, 75, 0.16);
}
.thumb {
  position: relative;
  aspect-ratio: 1 / 1;
  background: #f5f7fa;
}
.thumb img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}
.discount-tag {
  position: absolute;
  top: 10px;
  left: 10px;
  background: #e4393c;
  color: #fff;
  font-size: 12px;
  padding: 2px 8px;
  border-radius: 20px;
  font-weight: 700;
}
.info {
  padding: 12px 14px 16px;
  display: flex;
  flex-direction: column;
  gap: 4px;
}
.name {
  font-weight: 600;
  font-size: 15px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.brand {
  font-size: 12px;
  color: #9ca3af;
}
.rating {
  font-size: 12px;
  color: #f59e0b;
}
.price-row {
  margin: 2px 0 8px;
}
.add-btn {
  width: 100%;
}
</style>