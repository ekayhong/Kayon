<script setup lang="ts">
import { computed, ref, onMounted, onUnmounted } from 'vue'
import apiClient from '@/api/client'
import AppSelect from '@/components/AppSelect.vue'

interface LogEntry {
  timestamp: string
  level: string
  message: string
  source: string
}

const logs = ref<LogEntry[]>([])
const loading = ref(false)
const error = ref('')
const configured = ref(true)
const inMemory = ref(false)
const lastRefresh = ref<Date | null>(null)
const purgeLoading = ref(false)
const purgeMessage = ref('')
const purgeDryRun = ref(false)
const purgeData = ref<any>(null)
const purgeMaxAgeHours = ref(24)

const sourceFilter = ref('')
const levelFilter = ref('')
const search = ref('')
const take = ref(100)
const refreshInterval = ref(30)

let autoRefreshTimer: ReturnType<typeof setInterval> | null = null

const sourceOptions = [
  { value: '', label: 'Toutes les APIs' },
  { value: 'kayon-api', label: 'Kayon API' },
  { value: 'kayon-billing', label: 'Billing API' },
  { value: 'kayon-documents', label: 'Documents API' },
  { value: 'kayon-social', label: 'Social API' },
  { value: 'kayon-functions-purge', label: 'Functions Purge' },
  { value: 'mongodb', label: 'MongoDB' },
]

const levelOptions = [
  { value: '', label: 'Tous les niveaux' },
  { value: 'Information', label: 'Information' },
  { value: 'Warning', label: 'Warning' },
  { value: 'Error', label: 'Error' },
  { value: 'Critical', label: 'Critical' },
]

const takeOptions = [
  { value: '50', label: '50 derniers' },
  { value: '100', label: '100 derniers' },
  { value: '200', label: '200 derniers' },
  { value: '500', label: '500 derniers' },
]

const levelMap: Record<string, string> = {
  Critical:    'badge-red',
  Error:       'badge-red',
  Warning:     'badge-yellow',
  Information: 'badge-blue',
  Verbose:     'badge-gray',
}

const levelCls = (l: string) => levelMap[l] ?? 'badge-gray'

const hasActiveFilters = computed(() =>
  Boolean(sourceFilter.value || levelFilter.value || search.value)
)

const emptyStateText = computed(() => {
  if (!configured.value) return 'Configurez Application Insights'
  if (levelFilter.value === 'Error' || levelFilter.value === 'Critical') {
    return `Aucun log ${levelFilter.value} trouvé sur la période (essayez "Tous les niveaux")`
  }
  if (hasActiveFilters.value) {
    return 'Aucun log ne correspond aux filtres actuels'
  }
  return 'Aucun log trouvé'
})

const activeFilterBadges = computed(() => {
  const badges: string[] = []
  if (sourceFilter.value) badges.push(`API: ${sourceFilter.value}`)
  if (levelFilter.value) badges.push(`Niveau: ${levelFilter.value}`)
  if (search.value) badges.push(`Recherche: ${search.value}`)
  if (take.value !== 100) badges.push(`Limite: ${take.value}`)
  return badges
})

async function load() {
  loading.value = true; error.value = ''
  try {
    const { data } = await apiClient.get('/api/logs', {
      params: {
        source: sourceFilter.value || undefined,
        level: levelFilter.value || undefined,
        search: search.value || undefined,
        take: take.value,
      },
    })
    configured.value = data.configured ?? true
    inMemory.value = data.inMemory ?? false
    logs.value = data.logs ?? []
    lastRefresh.value = new Date()
  } catch (e: any) {
    const detail = e.response?.data?.detail
    const msg = e.response?.data?.error ?? e.message ?? 'Erreur inconnue'
    error.value = detail ? `${msg} — ${detail}` : msg
  } finally { loading.value = false }
}

function setInterval_(s: number) {
  refreshInterval.value = s
  if (autoRefreshTimer) clearInterval(autoRefreshTimer)
  autoRefreshTimer = setInterval(load, s * 1000)
}

onMounted(() => {
  load()
  autoRefreshTimer = setInterval(load, refreshInterval.value * 1000)
})

onUnmounted(() => { if (autoRefreshTimer) clearInterval(autoRefreshTimer) })

async function triggerPurge() {
  const msg = purgeDryRun.value 
    ? 'Cela va compter les utilisateurs à supprimer (sans rien supprimer).' 
    : 'Êtes-vous sûr de vouloir supprimer les utilisateurs en attente expirés ?'
  const confirmed = window.confirm(msg)
  if (!confirmed) return

  purgeLoading.value = true
  purgeMessage.value = ''
  purgeData.value = null
  try {
    const maxAgeHours = Math.max(1, Number(purgeMaxAgeHours.value) || 24)
    const { data } = await apiClient.post('/api/logs/trigger-purge', null, {
      params: { dryRun: purgeDryRun.value, maxAgeHours }
    })
    purgeData.value = data
    purgeMessage.value = `✓ ${data.message}`
    // Rafraîchir les logs après 1 seconde sauf si dry-run
    if (!purgeDryRun.value) setTimeout(() => load(), 1000)
  } catch (e: any) {
    const msg = e.response?.data?.error ?? e.message ?? 'Erreur inconnue'
    purgeMessage.value = `✗ Erreur: ${msg}`
  } finally {
    purgeLoading.value = false
  }
}
</script>

<template>
  <div>
    <div class="page-header">
      <div>
        <div class="page-title">Logs</div>
        <div class="page-subtitle">
          {{ logs.length }} entrée(s)
          <span v-if="lastRefresh"> · {{ lastRefresh.toLocaleTimeString('fr-FR') }}</span>
        </div>
      </div>
      <div class="header-actions">
        <div class="interval-btns">
          <span style="font-size:0.8rem;color:var(--text-3);">Auto :</span>
          <button v-for="s in [15, 30, 45]" :key="s"
            class="btn btn-sm" :class="refreshInterval === s ? 'btn-primary' : 'btn-secondary'"
            @click="setInterval_(s)">{{ s }}s</button>
        </div>
        <button class="btn btn-secondary" @click="load" :disabled="loading">
          {{ loading ? '...' : '↻' }}
        </button>
        <button class="btn btn-accent" @click="triggerPurge" :disabled="purgeLoading" title="Déclencher le purge des utilisateurs en attente expiré">
          {{ purgeLoading ? '...' : '🗑️ Purge' }}
        </button>
        <label style="display: flex; align-items: center; gap: 0.4rem; font-size: 0.85rem; color: var(--text-2);">
          MaxAge(h)
          <input
            v-model.number="purgeMaxAgeHours"
            type="number"
            min="1"
            step="1"
            class="form-input"
            style="width: 84px; padding: 0.35rem 0.45rem;"
          />
        </label>
        <div style="display:flex; align-items:center; gap:0.3rem;">
          <button class="btn btn-sm btn-secondary" @click="purgeMaxAgeHours = 1">1h</button>
          <button class="btn btn-sm btn-secondary" @click="purgeMaxAgeHours = 6">6h</button>
          <button class="btn btn-sm btn-secondary" @click="purgeMaxAgeHours = 24">24h</button>
        </div>
        <label style="display: flex; align-items: center; gap: 0.4rem; font-size: 0.85rem; color: var(--text-2);">
          <input type="checkbox" v-model="purgeDryRun" />
          Dry-run
        </label>
      </div>
    </div>

    <!-- Message de purge -->
    <div v-if="purgeMessage" class="alert" :class="purgeMessage.startsWith('✓') ? 'alert-success' : 'alert-error'">
      {{ purgeMessage }}
    </div>

    <!-- Diagnostic de purge -->
    <div v-if="purgeData" class="alert alert-info" style="font-size: 0.85rem;">
      <div><strong>Diagnostic purge:</strong></div>
      <div>• UTC maintenant: {{ purgeData.utcNow }}</div>
      <div>• Seuil (< à): {{ purgeData.threshold }}</div>
      <div>• maxAgeHours: {{ purgeData.maxAgeHours }}</div>
      <div>• Total en attente: {{ purgeData.totalPendingBefore }}</div>
      <div>• Éligibles à suppression: {{ purgeData.eligibleBefore }}</div>
      <div>• Supprimés: {{ purgeData.deletedCount }}</div>
      <div v-if="purgeData.dryRun" style="color: var(--text-accent);">⚠ Mode sec (dry-run)</div>
    </div>

    <!-- Mode in-memory -->
    <div v-if="inMemory" class="alert alert-warning">
      ⚠ Application Insights non configuré — affichage des logs in-memory (1000 derniers)
    </div>

    <!-- App Insights non configuré sans fallback -->
    <div v-if="!configured" class="alert alert-error">
      ⚠ Application Insights non configuré — renseignez <code>ApplicationInsights:AppId</code>,
      <code>TenantId</code>, <code>ClientId</code> et <code>ClientSecret</code> dans les appsettings.
    </div>

    <div v-if="error" class="alert alert-error">⚠ {{ error }}</div>

    <!-- Filtres -->
    <div class="filters">
      <AppSelect v-model="sourceFilter" :options="sourceOptions" @update:modelValue="load" />
      <AppSelect v-model="levelFilter" :options="levelOptions" @update:modelValue="load" />
      <AppSelect
        :modelValue="String(take)"
        :options="takeOptions"
        @update:modelValue="v => { take = Number(v); load() }"
      />
      <input
        v-model="search"
        class="form-input search-input"
        type="text"
        placeholder="Rechercher..."
        @keyup.enter="load"
      />
    </div>

    <div v-if="activeFilterBadges.length" class="active-filters">
      <span class="active-filters-label">Filtres actifs :</span>
      <span v-for="badge in activeFilterBadges" :key="badge" class="active-filter-chip">
        {{ badge }}
      </span>
    </div>

    <div v-if="loading && logs.length === 0" class="loading-text">Chargement...</div>
    <div v-else class="table-wrap">
      <table>
        <thead>
          <tr>
            <th style="width:160px;">Horodatage</th>
            <th style="width:110px;">Niveau</th>
            <th style="width:160px;" class="hide-mobile">Source</th>
            <th>Message</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="(log, i) in logs" :key="i"
            :class="{ 'row-error': log.level === 'Error' || log.level === 'Critical' }">
            <td style="white-space:nowrap;font-size:0.78rem;color:var(--text-3);">
              {{ new Date(log.timestamp).toLocaleString('fr-FR') }}
            </td>
            <td>
              <span class="badge" :class="levelCls(log.level)">{{ log.level }}</span>
            </td>
            <td class="hide-mobile" style="font-size:0.78rem;color:var(--text-3);">
              {{ log.source || '—' }}
            </td>
            <td class="log-msg">{{ log.message }}</td>
          </tr>
          <tr v-if="logs.length === 0 && !loading">
            <td colspan="4">
              <div class="empty-state">
                <div class="empty-state-icon">📋</div>
                <div class="empty-state-text">
                  {{ emptyStateText }}
                </div>
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<style scoped>
.header-actions { display: flex; align-items: center; gap: 0.75rem; }
.interval-btns { display: flex; align-items: center; gap: 0.4rem; }
.filters {
  display: flex; gap: 0.75rem; flex-wrap: wrap;
  align-items: center; margin-bottom: 1.5rem;
}
.search-input { flex: 1; min-width: 180px; }
.active-filters {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 0.45rem;
  margin-bottom: 1rem;
}
.active-filters-label {
  font-size: 0.78rem;
  color: var(--text-3);
}
.active-filter-chip {
  font-size: 0.74rem;
  color: var(--text-2);
  background: var(--surface-2, #f5f6f8);
  border: 1px solid var(--border);
  border-radius: 999px;
  padding: 0.15rem 0.5rem;
}
.log-msg {
  font-family: 'Menlo', 'Consolas', monospace;
  font-size: 0.8rem;
  word-break: break-word;
  max-width: 600px;
}
.row-error td { background: #fff5f5; }
</style>
