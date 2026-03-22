<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth.store'

const router = useRouter()
const auth = useAuthStore()

const email = ref('')
const password = ref('')
const showPassword = ref(false)
const error = ref('')
const loading = ref(false)

async function handleLogin() {
  error.value = ''
  loading.value = true
  try {
    await auth.login({ email: email.value, password: password.value })
    router.push({ name: 'dashboard' })
  } catch (e: any) {
    error.value = e.response?.data?.message ?? 'Identifiants invalides'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="login-page">
    <!-- Left panel — branding -->
    <div class="login-brand">
      <div class="brand-content">
        <div class="brand-logo">K</div>
        <h1>Kayon</h1>
        <p>Plateforme de gestion immobilière</p>
      </div>
      <div class="brand-dots"></div>
    </div>

    <!-- Right panel — form -->
    <div class="login-panel">
      <div class="login-box">
        <div class="login-header">
          <h2>Connexion</h2>
          <p>Accès réservé aux administrateurs</p>
        </div>

        <div v-if="error" class="alert alert-error">
          <span>⚠</span> {{ error }}
        </div>

        <form @submit.prevent="handleLogin" class="login-form">
          <div class="form-group">
            <label class="form-label">Adresse email</label>
            <div class="input-wrap">
              <span class="input-icon">✉</span>
              <input
                v-model="email"
                type="email"
                class="form-input with-icon"
                placeholder="admin@kayon.fr"
                autocomplete="email"
                required
              />
            </div>
          </div>

          <div class="form-group">
            <label class="form-label">Mot de passe</label>
            <div class="input-wrap">
              <span class="input-icon">🔒</span>
              <input
                v-model="password"
                :type="showPassword ? 'text' : 'password'"
                class="form-input with-icon with-icon-right"
                placeholder="••••••••"
                autocomplete="current-password"
                required
              />
              <button
                type="button"
                class="input-icon-right"
                @click="showPassword = !showPassword"
                tabindex="-1"
              >
                {{ showPassword ? '🙈' : '👁' }}
              </button>
            </div>
          </div>

          <button type="submit" class="btn btn-primary btn-login" :disabled="loading">
            <span v-if="loading" class="spinner"></span>
            {{ loading ? 'Connexion...' : 'Se connecter' }}
          </button>
        </form>
      </div>
    </div>
  </div>
</template>

<style scoped>
.login-page {
  display: flex;
  min-height: 100vh;
}

/* ── Brand panel ── */
.login-brand {
  flex: 1;
  background: linear-gradient(135deg, #0f172a 0%, #1e1b4b 50%, #312e81 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
  overflow: hidden;
}
.login-brand::before {
  content: '';
  position: absolute;
  width: 400px;
  height: 400px;
  background: radial-gradient(circle, rgba(99,102,241,0.3) 0%, transparent 70%);
  top: -100px;
  right: -100px;
}
.login-brand::after {
  content: '';
  position: absolute;
  width: 300px;
  height: 300px;
  background: radial-gradient(circle, rgba(99,102,241,0.2) 0%, transparent 70%);
  bottom: -50px;
  left: -50px;
}
.brand-content {
  text-align: center;
  color: white;
  z-index: 1;
}
.brand-logo {
  width: 72px;
  height: 72px;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  border-radius: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 2rem;
  font-weight: 800;
  margin: 0 auto 1rem;
  box-shadow: 0 8px 32px rgba(99,102,241,0.4);
}
.brand-content h1 {
  font-size: 2.5rem;
  font-weight: 800;
  letter-spacing: -0.02em;
  margin-bottom: 0.5rem;
}
.brand-content p {
  color: rgba(255,255,255,0.6);
  font-size: 1rem;
}

/* ── Form panel ── */
.login-panel {
  width: 480px;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2rem;
  background: var(--bg);
}
.login-box {
  width: 100%;
  max-width: 380px;
}
.login-header {
  margin-bottom: 2rem;
}
.login-header h2 {
  font-size: 1.75rem;
  font-weight: 700;
  color: var(--text);
  margin-bottom: 0.25rem;
}
.login-header p {
  color: var(--text-3);
  font-size: 0.875rem;
}
.login-form { display: flex; flex-direction: column; gap: 1.25rem; }

/* Input with icon */
.input-wrap { position: relative; }
.input-icon {
  position: absolute;
  left: 0.75rem;
  top: 50%;
  transform: translateY(-50%);
  font-size: 0.9rem;
  pointer-events: none;
  opacity: 0.5;
}
.input-icon-right {
  position: absolute;
  right: 0.5rem;
  top: 50%;
  transform: translateY(-50%);
  background: none;
  border: none;
  cursor: pointer;
  font-size: 0.9rem;
  padding: 0.25rem;
  opacity: 0.5;
  transition: opacity 0.15s;
}
.input-icon-right:hover { opacity: 1; }
.form-input.with-icon { padding-left: 2.25rem; }
.form-input.with-icon-right { padding-right: 2.25rem; }

.btn-login {
  width: 100%;
  justify-content: center;
  padding: 0.75rem;
  font-size: 0.95rem;
  margin-top: 0.5rem;
  border-radius: var(--radius-sm);
  gap: 0.5rem;
}

/* Spinner */
.spinner {
  width: 16px;
  height: 16px;
  border: 2px solid rgba(255,255,255,0.3);
  border-top-color: white;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
  flex-shrink: 0;
}
@keyframes spin { to { transform: rotate(360deg); } }

/* Responsive */
@media (max-width: 768px) {
  .login-brand { display: none; }
  .login-panel { width: 100%; }
}
</style>
