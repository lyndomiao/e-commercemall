<template>
  <div class="container login-wrap">
    <el-card class="login-card">
      <div class="login-title">Sign in to Ethio Mall</div>
      <p class="muted hint">Demo: any email + a password of 4 or more characters</p>
      <el-form :model="form" @submit.prevent="submit">
        <el-form-item>
          <el-input v-model="form.email" placeholder="Email, e.g. demo@mall.com" size="large" />
        </el-form-item>
        <el-form-item>
          <el-input v-model="form.password" type="password" placeholder="Password" size="large" show-password />
        </el-form-item>
        <el-button type="primary" size="large" class="login-btn" :loading="loading" @click="submit">Sign In</el-button>
      </el-form>
    </el-card>
  </div>
</template>

<script setup>
import { ref } from 'vue';
import { useRouter, useRoute } from 'vue-router';
import { ElMessage } from 'element-plus';
import { useAuthStore } from '../stores/auth.js';

const router = useRouter();
const route = useRoute();
const auth = useAuthStore();

const form = ref({ email: 'demo@mall.com', password: '' });
const loading = ref(false);

async function submit() {
  if (!form.value.email || !form.value.password) {
    ElMessage.warning('Please enter email and password');
    return;
  }
  loading.value = true;
  try {
    await auth.login(form.value.email, form.value.password);
    ElMessage.success('Signed in successfully');
    router.push(route.query.redirect || '/');
  } catch (e) {
    ElMessage.error(e.message);
  } finally {
    loading.value = false;
  }
}
</script>

<style scoped>
.login-wrap {
  display: flex;
  justify-content: center;
  padding-top: 60px;
}
.login-card {
  width: 380px;
  border-radius: 14px;
}
.login-title {
  font-size: 20px;
  font-weight: 700;
  margin-bottom: 6px;
}
.hint {
  font-size: 13px;
  margin-bottom: 18px;
}
.login-btn {
  width: 100%;
}
</style>