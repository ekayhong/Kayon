<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { addressAdminService } from '@/api/address-admin.service'
import type { AddressLookupConfig, AddressLookupMetrics } from '@/types'

const loading = ref(true)
const saving = ref(false)
const error = ref('')
const metrics = ref<AddressLookupMetrics | null>(null)
const config = ref<AddressLookupConfig | null>(null)
const fallbackEnabled = ref(true)
const refreshInterval = ref(30)
const lastRefresh = ref<Date | null>(null)
let timer: ReturnType<typeof setInterval> | null = null

const providerRows = computed(() => metrics.value?.providers ?? [])
const cacheHitPercent = computed(() => {
  if (!metrics.value) return 0
  return Math.round(metrics.value.cacheHitRate * 10000) / 100
})

function statusClass(successes: number, attempts: number) {
  if (attempts === 0) return 'badge-gray'
  const ratio = successes / attempts
  if (ratio >= 0.8) return 'badge-green'
  if (ratio >= 0.5) return 'badge-yellow'
  return 'badge-red'
}

async function refresh() {
  error.value = ''
  try {
    const [metricsData, configData] = await Promise.all([
      addressAdminService.getMetrics(),
      addressAdminService.getConfig(),
    ])

    metrics.value = metricsData
    config.value = configData
    fallbackEnabled.value = configData.fallbackEnabled
    lastRefresh.value = new Date()
  } catch (e: any) {
    error.value = e?.response?.data?.message ?? e?.message ?? 'Erreur inconnue'
  } finally {
    loading.value = false
  }
}

async function saveFallbackSetting() {
  if (!config.value) return

  saving.value = true
  error.value = ''
  const previous = config.value.fallbackEnabled

  try {
    const updated = await addressAdminService.updateConfig({
      fallbackEnabled: fallbackEnabled.value,
    })
    config.value = updated
    fallbackEnabled.value = updated.fallbackEnabled
  } catch (e: any) {
    fallbackEnabled.value = previous
    error.value = e?.response?.data?.message ?? e?.message ?? 'Impossible de sauvegarder la configuration'
  } finally {
    saving.value = false
  }
}

function setAutoRefresh(seconds: number) {
  refreshInterval.value = seconds
  if (timer) {
    clearInterval(timer)
  }
  timer = setInterval(refresh, seconds * 1000)
}

onMounted(async () => {
  await refresh()
  timer = setInterval(refresh, refreshInterval.value * 1000)
})

onUnmounted(() => {
  if (timer) {
    clearInterval(timer)
  }
})
</script>

<template>
  <div>
    <div class="page-header">
      <div>
        <div class="page-title">Address Lookup</div>
        <div class="page-subtitle">
          Pilotage du fallback et métriques fournisseurs
          <span v-if="lastRefresh"> · {{ lastRefresh.toLocaleTimeString('fr-FR') }}</span>
        </div>
      </div>
      <div class="header-actions">
        <div class="interval-btns">
          <span style="font-size:0.8rem;color:var(--text-3);">Auto :</span>
          <button
            v-for="s in [15, 30, 45]"
            :key="s"
            class="btn btn-sm"
            :class="refreshInterval === s ? 'btn-primary' : 'btn-secondary'"
            @click="setAutoRefresh(s)">
            {{ s }}s
          </button>
        </div>
        <button class="btn btn-secondary" @click="refresh">↻ Rafraîchir</button>
      </div>
    </div>

    <div v-if="error" class="alert-error">{{ error }}</div>

    <div v-if="loading" class="loading-text">Chargement...</div>

    <template v-else>
      <div class="cards-grid" style="margin-bottom: 1rem;">
        <div class="service-card">
          <div class="card-title">Fallback fournisseur</div>
          <div class="toggle-row">
            <label class="switch">
              <input
                type="checkbox"
                :checked="fallbackEnabled"
                :disabled="saving"
                @change="fallbackEnabled = !fallbackEnabled; saveFallbackSetting()" />
              <span class="slider"></span>
            </label>
            <span class="toggle-label">
              {{ fallbackEnabled ? 'Activé (BAN → Nominatim)' : 'Désactivé (BAN uniquement)' }}
            </span>
          </div>
        </div>

        <div class="service-card">
          <div class="card-title">Cache</div>
          <div class="kpi">{{ cacheHitPercent }}%</div>
          <div class="kpi-sub">Hit rate · {{ metrics?.cacheHits ?? 0 }} hits / {{ metrics?.requests ?? 0 }} requêtes</div>
        </div>

        <div class="service-card">
          <div class="card-title">Volume</div>
          <div class="kpi">{{ metrics?.requests ?? 0 }}</div>
          <div class="kpi-sub">requêtes totales</div>
        </div>
      </div>

      <div class="service-card">
        <div class="card-title" style="margin-bottom:0.75rem;">Fournisseurs</div>
        <div class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th>Fournisseur</th>
                <th>Tentatives</th>
                <th>Succès</th>
                <th>Échecs</th>
                <th>Latence moyenne</th>
                <th>Qualité</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="provider in providerRows" :key="provider.provider">
                <td>{{ provider.provider }}</td>
                <td>{{ provider.attempts }}</td>
                <td>{{ provider.successes }}</td>
                <td>{{ provider.failures }}</td>
                <td>{{ provider.averageLatencyMs }} ms</td>
                <td>
                  <span class="badge" :class="statusClass(provider.successes, provider.attempts)">
                    {{ provider.attempts === 0 ? 'N/A' : Math.round((provider.successes / provider.attempts) * 100) + '%' }}
                  </span>
                </td>
              </tr>
              <tr v-if="providerRows.length === 0">
                <td colspan="6" class="empty-row">Aucune donnée fournisseur pour le moment.</td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </template>
  </div>
</template>

<style scoped>
.header-actions { display: flex; align-items: center; gap: 0.75rem; }
.interval-btns { display: flex; align-items: center; gap: 0.4rem; }
.cards-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 1rem;
}
.service-card {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 12px;
  padding: 1rem;
}
.card-title {
  font-weight: 600;
  font-size: 0.9rem;
  color: var(--text);
}
.kpi {
  font-size: 1.8rem;
  font-weight: 700;
  color: var(--text);
  margin-top: 0.35rem;
}
.kpi-sub {
  color: var(--text-3);
  font-size: 0.8rem;
}
.alert-error {
  background: rgba(220, 38, 38, 0.08);
  color: var(--red);
  border: 1px solid rgba(220, 38, 38, 0.25);
  border-radius: 10px;
  padding: 0.65rem 0.8rem;
  margin-bottom: 1rem;
}
.toggle-row {
  margin-top: 0.6rem;
  display: flex;
  align-items: center;
  gap: 0.75rem;
}
.toggle-label {
  font-size: 0.85rem;
  color: var(--text-2);
}
.switch {
  position: relative;
  display: inline-block;
  width: 44px;
  height: 24px;
}
.switch input {
  opacity: 0;
  width: 0;
  height: 0;
}
.slider {
  position: absolute;
  cursor: pointer;
  inset: 0;
  background-color: #9ca3af;
  transition: .2s;
  border-radius: 999px;
}
.slider:before {
  position: absolute;
  content: '';
  height: 18px;
  width: 18px;
  left: 3px;
  top: 3px;
  background-color: white;
  transition: .2s;
  border-radius: 50%;
}
input:checked + .slider {
  background-color: var(--primary);
}
input:checked + .slider:before {
  transform: translateX(20px);
}
.table-wrap {
  overflow-x: auto;
}
.table {
  width: 100%;
  border-collapse: collapse;
}
.table th,
.table td {
  text-align: left;
  padding: 0.65rem 0.5rem;
  border-bottom: 1px solid var(--border);
  font-size: 0.84rem;
}
.table thead th {
  color: var(--text-3);
  font-weight: 600;
}
.empty-row {
  color: var(--text-3);
  text-align: center !important;
}
</style>
