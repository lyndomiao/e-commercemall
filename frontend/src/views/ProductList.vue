<template>
  <div class="container">
    <div class="page-title">
      All Products
      <span v-if="keyword" class="muted search-tip">· Results for “{{ keyword }}”</span>
    </div>

    <div class="list-layout">
      <aside class="filters">
        <div class="filter-block">
          <div class="filter-title">Categories</div>
          <ul class="cat-list">
            <li :class="{ active: !category }" @click="setCategory('')">All</li>
            <li
              v-for="c in categories"
              :key="c.id"
              :class="{ active: category === c.id }"
              @click="setCategory(c.id)"
            >
              {{ c.icon }} {{ c.name }}
            </li>
          </ul>
        </div>
      </aside>

      <section class="results">
        <div class="toolbar">
          <span class="muted">{{ total }} products</span>
          <el-select v-model="sort" style="width: 180px" @change="applySort">
            <el-option label="Default" value="" />
            <el-option label="Price: Low to High" value="price_asc" />
            <el-option label="Price: High to Low" value="price_desc" />
            <el-option label="Top Rated" value="rating" />
          </el-select>
        </div>

        <div v-loading="loading" class="product-grid">
          <ProductCard v-for="p in items" :key="p.id" :product="p" />
        </div>

        <el-empty v-if="!loading && items.length === 0" description="No products found" />

        <div v-if="totalPages > 1" class="pager">
          <el-pagination
            background
            layout="prev, pager, next"
            :current-page="page"
            :page-size="pageSize"
            :total="total"
            @current-change="changePage"
          />
        </div>
      </section>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, watch, onMounted } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import ProductCard from '../components/ProductCard.vue';
import { fetchProducts, fetchCategories } from '../api/products.api.js';

const route = useRoute();
const router = useRouter();

const categories = ref([]);
const items = ref([]);
const total = ref(0);
const page = ref(1);
const pageSize = ref(12);
const totalPages = ref(1);
const loading = ref(false);
const sort = ref(route.query.sort || '');

const keyword = computed(() => route.query.q || '');
const category = computed(() => route.query.category || '');

async function load() {
  loading.value = true;
  try {
    const res = await fetchProducts({
      category: category.value,
      q: keyword.value,
      sort: sort.value,
      page: page.value,
      pageSize: pageSize.value
    });
    items.value = res.items;
    total.value = res.total;
    totalPages.value = res.totalPages;
  } catch {
    items.value = [];
  } finally {
    loading.value = false;
  }
}

function updateQuery(patch) {
  const query = { ...route.query, ...patch };
  Object.keys(query).forEach((k) => {
    if (query[k] === undefined || query[k] === '') delete query[k];
  });
  router.push({ name: 'products', query });
}

function setCategory(id) {
  page.value = 1;
  updateQuery({ category: id || undefined });
}

function applySort() {
  page.value = 1;
  updateQuery({ sort: sort.value || undefined });
}

function changePage(p) {
  page.value = p;
  load();
}

watch(
  () => route.query,
  () => {
    page.value = 1;
    sort.value = route.query.sort || '';
    load();
  }
);

onMounted(async () => {
  try {
    categories.value = await fetchCategories();
  } catch {
    categories.value = [];
  }
  load();
});
</script>

<style scoped>
.search-tip {
  font-size: 14px;
  font-weight: 400;
}
.list-layout {
  display: grid;
  grid-template-columns: 220px 1fr;
  gap: 24px;
  align-items: start;
}
.filters {
  background: #fff;
  border: 1px solid #eef1f4;
  border-radius: 12px;
  padding: 16px;
  position: sticky;
  top: 84px;
}
.filter-title {
  font-weight: 700;
  margin-bottom: 12px;
}
.cat-list {
  list-style: none;
  padding: 0;
  margin: 0;
}
.cat-list li {
  padding: 9px 12px;
  border-radius: 8px;
  cursor: pointer;
  color: #374151;
  font-size: 14px;
}
.cat-list li:hover {
  background: var(--brand-green-light);
}
.cat-list li.active {
  background: var(--brand-green);
  color: #fff;
  font-weight: 600;
}
.toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 16px;
}
.pager {
  display: flex;
  justify-content: center;
  margin: 28px 0;
}
@media (max-width: 860px) {
  .list-layout {
    grid-template-columns: 1fr;
  }
  .filters {
    position: static;
  }
}
</style>