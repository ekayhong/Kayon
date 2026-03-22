<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { agenciesService } from '@/api/agencies.service'
import { usersService } from '@/api/users.service'
import { useAuthStore } from '@/stores/auth.store'

const auth = useAuthStore()
const loading = ref(true)
const stats = ref({ totalAgencies: 0, totalUsers: 0 })

onMounted(async () => {
  try {
    const [a, u] = await Promise.all([
      agenciesService.getAll(1, 1),
      usersService.getAll(1, 1),
    ])
    stats.value.totalAgencies = a.totalCount
    stats.value.totalUsers = u.totalCount
  } finally {
    loading.value = false
  }
})
</script>

<template>
  <div>
    <div class="welcome-banner">
      <div>
        <h2>Bonjour, {{ auth.user?.firstName }} 👋</h2>
        <p>Voici un aperçu de votre plateforme</p>
      </div>
    </div>

    <div v-if="loading" class="loading-text">Chargement...</div>
    <div v-else class="stats-grid">
      <div class="stat-card">
        <div class="stat-icon" style="background: #e0e7ff; color: #6366f1;">⊞</div>
        <div class="stat-body">
          <div class="stat-value">{{ stats.totalAgencies }}</div>
          <div class="stat-label">Agences</div>
        </div>
        <div class="stat-trend">↑</div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: #dcfce7; color: #16a34a;">◉</div>
        <div class="stat-body">
          <div class="stat-value">{{ stats.totalUsers }}</div>
          <div class="stat-label">Utilisateurs</div>
        </div>
        <div class="stat-trend">↑</div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.welcome-banner {
  background: linear-gradient(135deg, #6366f1 0%, #8b5cf6 100%);
  border-radius: var(--radius);
  padding: 1.5rem 2rem;
  margin-bottom: 1.5rem;
  color: white;
}
.welcome-banner h2 { font-size: 1.3rem; font-weight: 700; margin-bottom: 0.25rem; }
.welcome-banner p { opacity: 0.8; font-size: 0.875rem; }

.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 1rem;
}
.stat-card {
  background: var(--surface);
  border-radius: var(--radius);
  padding: 1.25rem;
  display: flex;
  align-items: center;
  gap: 1rem;
  border: 1px solid var(--border);
  box-shadow: var(--shadow-sm);
  transition: box-shadow 0.15s;
}
.stat-card:hover { box-shadow: var(--shadow); }
.stat-icon {
  width: 48px;
  height: 48px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.25rem;
  flex-shrink: 0;
}
.stat-body { flex: 1; }
.stat-value { font-size: 1.75rem; font-weight: 700; color: var(--text); line-height: 1; }
.stat-label { font-size: 0.8rem; color: var(--text-3); margin-top: 0.25rem; }
.stat-trend { font-size: 1rem; color: var(--green); }
</style>
