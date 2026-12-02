<template>
  <div class="home">
    <section class="hero">
      <div class="container hero-inner">
        <div class="hero-text">
          <h1>Discover Great Tech,<br />Shop All in One Place</h1>
          <p>Handpicked phones, laptops, audio and wearables — genuine products with fast delivery.</p>
          <div class="hero-actions">
            <el-button type="primary" size="large" @click="$router.push('/products')">Shop Now</el-button>
            <el-button size="large" @click="scrollToFeatures">Learn More</el-button>
          </div>
          <div class="hero-badges">
            <span>✅ Genuine Products</span>
            <span>🚚 Fast Delivery</span>
            <span>💬 24/7 Support</span>
          </div>
        </div>
        <div class="hero-art">🛍️</div>
      </div>
    </section>

    <div class="container">
      <section>
        <div class="section-title">Popular Categories</div>
        <div class="cat-grid">
          <router-link
            v-for="c in categories"
            :key="c.id"
            class="cat-card"
            :to="{ name: 'products', query: { category: c.id } }"
          >
            <span class="cat-icon">{{ c.icon }}</span>
            <span class="cat-name">{{ c.name }}</span>
          </router-link>
        </div>
      </section>

      <section>
        <div class="section-head">
          <div class="section-title">Recommended for You</div>
          <router-link to="/products" class="more">View All →</router-link>
        </div>
        <div v-loading="loading" class="product-grid">
          <ProductCard v-for="p in featured" :key="p.id" :product="p" />
        </div>
      </section>

      <section id="features" class="feature-strip">
        <div v-for="f in features" :key="f.title" class="feature">
          <div class="feature-icon">{{ f.icon }}</div>
          <div>
            <div class="feature-title">{{ f.title }}</div>
            <div class="feature-desc">{{ f.desc }}</div>
          </div>
        </div>
      </section>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue';
import ProductCard from '../components/ProductCard.vue';
import { fetchProducts, fetchCategories } from '../api/products.api.js';

const categories = ref([]);
const featured = ref([]);
const loading = ref(false);


const features = [
  { icon: '🚚', title: 'Fast Delivery', desc: 'Same-day in Addis Ababa' },
  { icon: '🛡️', title: 'Genuine Guarantee', desc: 'Authorized, or double refund' },
  { icon: '↩️', title: '7-Day Returns', desc: 'Change your mind, no worries' },
  { icon: '💳', title: 'Secure Payment', desc: 'Telebirr & cash on delivery' }
];

onMounted(async () => {

  loading.value = true;
  try {
    const [cats, list] = await Promise.all([fetchCategories(), fetchProducts({ pageSize: 8 })]);
    categories.value = cats;
    featured.value = list.items;
  } catch {
    /* ignore */
  } finally {
    loading.value = false;
  }
});

function scrollToFeatures() {
  document.getElementById('features')?.scrollIntoView({ behavior: 'smooth' });
}
</script>

<style scoped>
.hero {
  background: linear-gradient(120deg, #0b7a36 0%, #12a44b 55%, #3cc46f 100%);
  color: #fff;
}
.hero-inner {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding-top: 48px;
  padding-bottom: 48px;
  gap: 24px;
}
.hero-text h1 {
  font-size: 38px;
  line-height: 1.25;
  margin: 0 0 16px;
}
.hero-text p {
  font-size: 16px;
  opacity: 0.92;
  margin: 0 0 24px;
}
.hero-actions {
  display: flex;
  gap: 12px;
  margin-bottom: 20px;
}
.hero-badges {
  display: flex;
  gap: 18px;
  font-size: 14px;
  opacity: 0.95;
}
.hero-art {
  font-size: 150px;
  line-height: 1;
  filter: drop-shadow(0 10px 20px rgba(0, 0, 0, 0.2));
}
.cat-grid {
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  gap: 14px;
}
.cat-card {
  background: #fff;
  border: 1px solid #eef1f4;
  border-radius: 12px;
  padding: 20px 10px;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  transition: all 0.15s;
}
.cat-card:hover {
  border-color: var(--brand-green);
  box-shadow: 0 8px 20px rgba(18, 164, 75, 0.15);
  transform: translateY(-3px);
}
.cat-icon {
  font-size: 34px;
}
.cat-name {
  font-weight: 600;
  color: #374151;
}
.section-head {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
}
.more {
  color: var(--brand-green);
  font-size: 14px;
}
.feature-strip {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 16px;
  margin: 36px 0 8px;
  background: #fff;
  border-radius: 14px;
  padding: 22px;
  border: 1px solid #eef1f4;
}
.feature {
  display: flex;
  align-items: center;
  gap: 12px;
}
.feature-icon {
  font-size: 28px;
}
.feature-title {
  font-weight: 700;
  color: #111827;
}
.feature-desc {
  font-size: 13px;
  color: #6b7280;
}
@media (max-width: 860px) {
  .hero-art {
    display: none;
  }
  .cat-grid {
    grid-template-columns: repeat(3, 1fr);
  }
  .feature-strip {
    grid-template-columns: repeat(2, 1fr);
  }
}
@media (max-width: 560px) {
  .hero-text h1 {
    font-size: 26px;
  }
  .cat-grid {
    grid-template-columns: repeat(2, 1fr);
  }
}
</style>