<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { donationsService } from '@/api/donations.service'
import type { Donation } from '@/types'

const donations = ref<Donation[]>([])
const loading = ref(false)
const error = ref('')
const filterStatus = ref('')
const filterInterval = ref('')

const filtered = computed(() =>
  donations.value.filter((d) => {
    if (filterStatus.value && d.status !== filterStatus.value) return false
    if (filterInterval.value && d.interval !== filterInterval.value) return false
    return true
  })
)

const totalCollected = computed(() =>
  filtered.value
    .filter((d) => d.status === 'Completed')
    .reduce((sum, d) => sum + d.amountMinor / 100, 0)
)

async function load() {
  loading.value = true; error.value = ''
  try {
    donations.value = await donationsService.getAll()
  } catch (e: any) {
    if (e.code === 'ERR_NETWORK' || e.code === 'ECONNREFUSED') {
      error.value = `Service billing inaccessible (${import.meta.env.VITE_BILLING_API_URL}) — vérifiez que le container kayon-billing tourne`
    } else {
      error.value = e.response?.data?.message ?? `Erreur ${e.response?.status ?? ''} — service billing indisponible ?`
    }
  } finally { loading.value = false }
}

function formatAmount(minor: number, currency: string) {
  return new Intl.NumberFormat('fr-FR', { style: 'currency', currency }).format(minor / 100)
}

const statusMap: Record<string, { label: string; cls: string }> = {
  Pending:   { label: 'En attente', cls: 'badge-yellow' },
  Completed: { label: 'Complété',   cls: 'badge-green' },
  Failed:    { label: 'Échoué',     cls: 'badge-red' },
  Cancelled: { label: 'Annulé',     cls: 'badge-gray' },
}

function statusInfo(s: string) {
  return statusMap[s] ?? { label: s, cls: 'badge-gray' }
}

onMounted(load)
</script>

<template>
  <div>
    <div class="page-header">
      <div>
        <div class="page-title">Dons</div>
        <div class="page-subtitle">{{ donations.length }} don(s) au total</div>
      </div>
      <div class="total-collected">
        Total collecté : <strong>{{ totalCollected.toFixed(2) }} €</strong>
      </div>
    </div>

    <div v-if="error" class="alert alert-error">⚠ {{ error }}</div>

    <!-- Filtres -->
    <div class="filters">
      <select v-model="filterStatus" class="form-input filter-select">
        <option value="">Tous les statuts</option>
        <option value="Pending">En attente</option>
        <option value="Completed">Complété</option>
        <option value="Failed">Échoué</option>
        <option value="Cancelled">Annulé</option>
      </select>
      <select v-model="filterInterval" class="form-input filter-select">
        <option value="">Tous les types</option>
        <option value="OneTime">Ponctuel</option>
        <option value="Monthly">Mensuel</option>
      </select>
      <span style="color:var(--text-3);font-size:0.85rem;">{{ filtered.length }} résultat(s)</span>
    </div>

    <div v-if="loading" class="loading-text">Chargement...</div>
    <div v-else class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>Date</th>
            <th>Email / Utilisateur</th>
            <th>Montant</th>
            <th>Type</th>
            <th>Statut</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="donation in filtered" :key="donation.id">
            <td style="color:var(--text-3);font-size:0.8rem;">
              {{ new Date(donation.createdAt).toLocaleDateString('fr-FR') }}
            </td>
            <td>{{ donation.customerEmail ?? donation.userId ?? '—' }}</td>
            <td style="font-weight:600;">
              {{ formatAmount(donation.amountMinor, donation.currency) }}
            </td>
            <td>
              <span class="badge" :class="donation.interval === 'Monthly' ? 'badge-purple' : 'badge-blue'">
                {{ donation.interval === 'Monthly' ? 'Mensuel' : 'Ponctuel' }}
              </span>
            </td>
            <td>
              <span class="badge" :class="statusInfo(donation.status).cls">
                {{ statusInfo(donation.status).label }}
              </span>
            </td>
          </tr>
          <tr v-if="filtered.length === 0">
            <td colspan="5">
              <div class="empty-state">
                <div class="empty-state-icon">💝</div>
                <div class="empty-state-text">Aucun don trouvé</div>
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<style scoped>
.total-collected {
  background: var(--green-bg);
  color: var(--green);
  padding: 0.5rem 1rem;
  border-radius: var(--radius-sm);
  font-size: 0.875rem;
}
.filters {
  display: flex;
  gap: 0.75rem;
  align-items: center;
  margin-bottom: 1.5rem;
  flex-wrap: wrap;
}
.filter-select { width: auto; }
</style>
