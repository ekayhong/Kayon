<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'
import apiClient, { billingClient, documentsClient, socialServiceClient } from '@/api/client'

interface HealthEntry {
  name: string
  status: string
  description?: string
  duration?: string
}

interface ServiceHealth {
  name: string
  url: string
  client: typeof apiClient
  status: 'Healthy' | 'Degraded' | 'Unhealthy' | 'Unreachable' | 'Loading'
  totalDurationMs: number
  entries: HealthEntry[]
  error?: string
}

const services = ref<ServiceHealth[]>([
  { name: 'Kayon API',     url: '/health', client: apiClient,       status: 'Loading', totalDurationMs: 0, entries: [] },
  { name: 'Billing API',   url: '/health', client: billingClient,   status: 'Loading', totalDurationMs: 0, entries: [] },
  { name: 'Documents API', url: '/health', client: documentsClient, status: 'Loading', totalDurationMs: 0, entries: [] },
  { name: 'Social API',    url: '/health', client: socialServiceClient, status: 'Loading', totalDurationMs: 0, entries: [] },
])

// MongoDB est récupéré depuis les entries de l'API principale via /health direct


const mongoHealth = ref<{ status: string; description?: string } | null>(null)
const lastRefresh = ref<Date | null>(null)
const refreshInterval = ref(30)
let timer: ReturnType<typeof setInterval> | null = null

const statusCls = (s: string) => ({
  'Healthy':     'badge-green',
  'Degraded':    'badge-yellow',
  'Unhealthy':   'badge-red',
  'Unreachable': 'badge-red',
  'Loading':     'badge-gray',
}[s] ?? 'badge-gray')

const statusIcon = (s: string) => ({
  'Healthy':     '✓',
  'Degraded':    '⚠',
  'Unhealthy':   '✗',
  'Unreachable': '✗',
  'Loading':     '…',
}[s] ?? '?')

async function checkService(svc: ServiceHealth) {
  svc.status = 'Loading'
  const t0 = Date.now()
  try {
    const { data } = await svc.client.get(svc.url, { headers: { Authorization: undefined } })
    svc.totalDurationMs = Date.now() - t0
    svc.status = data.status ?? 'Healthy'
    svc.entries = Array.isArray(data.entries)
      ? data.entries.map((e: any) => ({ name: e.name, status: e.status, description: e.description, duration: e.duration }))
      : Object.entries(data.entries ?? {}).map(([k, v]: [string, any]) => ({ name: k, status: v.status, description: v.description, duration: v.duration }))
    // Extraire MongoDB depuis les entries de l'API principale
    if (svc.name === 'Kayon API') {
      const mongo = svc.entries.find(e => e.name.toLowerCase().includes('mongo'))
      if (mongo) mongoHealth.value = { status: mongo.status, description: mongo.description }
    }
  } catch (e: any) {
    svc.totalDurationMs = Date.now() - t0
    svc.status = 'Unreachable'
    svc.error = e.message
    console.error(`[Health] ${svc.name}`, e)
  }
}

async function refresh() {
  await Promise.all(services.value.map(checkService))
  lastRefresh.value = new Date()
}

function setAutoRefresh(s: number) {
  refreshInterval.value = s
  if (timer) clearInterval(timer)
  timer = setInterval(refresh, s * 1000)
}

onMounted(() => {
  refresh()
  timer = setInterval(refresh, refreshInterval.value * 1000)
})
onUnmounted(() => { if (timer) clearInterval(timer) })
</script>

<template>
  <div>
    <div class="page-header">
      <div>
        <div class="page-title">Monitoring</div>
        <div class="page-subtitle">
          Health des services
          <span v-if="lastRefresh"> · {{ lastRefresh.toLocaleTimeString('fr-FR') }}</span>
        </div>
      </div>
      <div class="header-actions">
        <div class="interval-btns">
          <span style="font-size:0.8rem;color:var(--text-3);">Auto :</span>
          <button v-for="s in [15, 30, 45]" :key="s"
            class="btn btn-sm" :class="refreshInterval === s ? 'btn-primary' : 'btn-secondary'"
            @click="setAutoRefresh(s)">{{ s }}s</button>
        </div>
        <button class="btn btn-secondary" @click="refresh">↻ Rafraîchir</button>
      </div>
    </div>

    <!-- MongoDB card -->
    <div class="section-title">Base de données</div>
    <div class="cards-grid" style="margin-bottom:1.5rem;">
      <div class="service-card" :class="mongoHealth ? `card-${mongoHealth.status.toLowerCase()}` : 'card-loading'">
        <div class="card-header">
          <span class="card-icon">🗄</span>
          <span class="card-name">MongoDB</span>
          <span class="badge" :class="mongoHealth ? statusCls(mongoHealth.status) : 'badge-gray'">
            {{ statusIcon(mongoHealth?.status ?? 'Loading') }}
            {{ mongoHealth?.status ?? 'Loading' }}
          </span>
        </div>
        <div v-if="mongoHealth?.description" class="card-desc">{{ mongoHealth.description }}</div>
        <div v-else-if="!mongoHealth" class="card-desc" style="color:var(--text-3);">En attente de l'API…</div>
      </div>
    </div>

    <!-- Services cards -->
    <div class="section-title">Services</div>
    <div class="cards-grid">
      <div v-for="svc in services" :key="svc.name"
        class="service-card" :class="`card-${svc.status.toLowerCase()}`">
        <div class="card-header">
          <span class="card-icon">{{ svc.name.includes('Billing') ? '💳' : svc.name.includes('Documents') ? '📄' : '⚙' }}</span>
          <span class="card-name">{{ svc.name }}</span>
          <span class="badge" :class="statusCls(svc.status)">
            {{ statusIcon(svc.status) }} {{ svc.status }}
          </span>
        </div>
        <div class="card-meta">
          <span v-if="svc.status !== 'Loading'">{{ svc.totalDurationMs }}ms</span>
          <span v-if="svc.error" class="error-text">{{ svc.error }}</span>
        </div>
        <div v-if="svc.entries.length" class="entries">
          <div v-for="e in svc.entries" :key="e.name" class="entry-row">
            <span class="badge badge-sm" :class="statusCls(e.status)">{{ e.status }}</span>
            <span class="entry-name">{{ e.name }}</span>
            <span v-if="e.description" class="entry-desc">{{ e.description }}</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.header-actions { display: flex; align-items: center; gap: 0.75rem; }
.interval-btns { display: flex; align-items: center; gap: 0.4rem; }
.section-title {
  font-size: 0.75rem;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  color: var(--text-3);
  margin-bottom: 0.75rem;
}
.cards-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 1rem;
}
.service-card {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 12px;
  padding: 1.25rem;
  transition: border-color 0.2s;
}
.card-healthy   { border-left: 3px solid var(--green); }
.card-degraded  { border-left: 3px solid var(--yellow); }
.card-unhealthy,
.card-unreachable { border-left: 3px solid var(--red); }
.card-loading   { border-left: 3px solid var(--border); }

.card-header {
  display: flex;
  align-items: center;
  gap: 0.6rem;
  margin-bottom: 0.5rem;
}
.card-icon { font-size: 1.1rem; }
.card-name { font-weight: 600; font-size: 0.95rem; flex: 1; }
.card-meta { font-size: 0.78rem; color: var(--text-3); margin-bottom: 0.5rem; }
.card-desc { font-size: 0.82rem; color: var(--text-2); }
.error-text { color: var(--red); }

.entries { display: flex; flex-direction: column; gap: 0.35rem; margin-top: 0.75rem; }
.entry-row { display: flex; align-items: center; gap: 0.5rem; font-size: 0.8rem; }
.entry-name { font-weight: 500; }
.entry-desc { color: var(--text-3); font-size: 0.75rem; }
.badge-sm { font-size: 0.65rem; padding: 0.1rem 0.4rem; }
</style>
