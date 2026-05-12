<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { agenciesService } from '@/api/agencies.service'
import { usersService } from '@/api/users.service'
import { useAuthStore } from '@/stores/auth.store'

const auth = useAuthStore()
const loading = ref(true)
const error = ref('')
const stats = ref<{ totalAgencies: number | null; totalUsers: number | null }>({
  totalAgencies: null,
  totalUsers: null,
})
const hasAnyStat = computed(
  () => stats.value.totalAgencies !== null || stats.value.totalUsers !== null,
)

onMounted(async () => {
  const [agenciesResult, usersResult] = await Promise.allSettled([
    agenciesService.getAll(1, 1),
    usersService.getAll(1, 1),
  ])

  if (agenciesResult.status === 'fulfilled') {
    stats.value.totalAgencies = agenciesResult.value.totalCount
  }

  if (usersResult.status === 'fulfilled') {
    stats.value.totalUsers = usersResult.value.totalCount
  }

  if (agenciesResult.status === 'rejected' || usersResult.status === 'rejected') {
    error.value = 'Certaines statistiques sont indisponibles pour le moment.'

    if (!hasAnyStat.value) {
      const firstError =
        agenciesResult.status === 'rejected'
          ? agenciesResult.reason
          : usersResult.status === 'rejected'
          ? usersResult.reason
          : null

      error.value =
        firstError?.response?.data?.message ??
        'Impossible de charger le tableau de bord'
    }
  }

  loading.value = false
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

    <div v-if="error" class="alert alert-error">⚠ {{ error }}</div>

    <div v-if="loading" class="loading-text">Chargement...</div>
    <div v-else-if="hasAnyStat" class="stats-grid">
      <div class="stat-card">
        <div class="stat-icon" style="background: #e0e7ff; color: #6366f1;">⊞</div>
        <div class="stat-body">
          <div class="stat-value">{{ stats.totalAgencies ?? '—' }}</div>
          <div class="stat-label">Agences</div>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: #dcfce7; color: #16a34a;">◉</div>
        <div class="stat-body">
          <div class="stat-value">{{ stats.totalUsers ?? '—' }}</div>
          <div class="stat-label">Utilisateurs</div>
        </div>
      </div>
    </div>
    <div v-else class="empty-state">
      Aucune statistique disponible pour le moment.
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

.empty-state {
  background: var(--surface);
  border: 1px dashed var(--border);
  border-radius: var(--radius);
  color: var(--text-3);
  padding: 1rem 1.25rem;
}
</style>
