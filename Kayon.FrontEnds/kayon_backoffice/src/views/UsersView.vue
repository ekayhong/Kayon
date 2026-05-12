<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { usersService } from '@/api/users.service'
import { agenciesService } from '@/api/agencies.service'
import type { User, Agency } from '@/types'
import AppSelect from '@/components/AppSelect.vue'

const users = ref<User[]>([])
const agencies = ref<Agency[]>([])
const loading = ref(false)
const error = ref('')
const totalCount = ref(0)
const togglingId = ref<string | null>(null)
const filterAgencyId = ref('')

const agencyOptions = computed(() => [
  { value: '', label: 'Tous les utilisateurs' },
  ...agencies.value.map(a => ({ value: a.id ?? '', label: a.legalName ?? '' })),
])

const roleMap: Record<string, { label: string; cls: string }> = {
  superadmin:    { label: 'Super Admin', cls: 'badge-purple' },
  administrator: { label: 'Admin',       cls: 'badge-blue' },
  manager:       { label: 'Manager',     cls: 'badge-yellow' },
  commercial:    { label: 'Commercial',  cls: 'badge-gray' },
}

function roleInfo(role: string) {
  return roleMap[role.toLowerCase()] ?? { label: role, cls: 'badge-gray' }
}

async function load() {
  loading.value = true; error.value = ''
  try {
    const r = filterAgencyId.value
      ? await usersService.getByAgency(filterAgencyId.value)
      : await usersService.getAll(1, 100)
    users.value = r.items; totalCount.value = r.totalCount
  } catch (e: any) { error.value = e.response?.data?.message ?? 'Erreur de chargement' }
  finally { loading.value = false }
}

async function toggleActive(user: User) {
  togglingId.value = user.id
  try {
    await usersService.toggleActive(user.id, !user.isActive)
    user.isActive = !user.isActive
  } catch (e: any) { error.value = e.response?.data?.message ?? 'Erreur' }
  finally { togglingId.value = null }
}

onMounted(async () => {
  const r = await agenciesService.getAll()
  agencies.value = r.items
  await load()
})
</script>

<template>
  <div>
    <div class="page-header">
      <div>
        <div class="page-title">Utilisateurs</div>
        <div class="page-subtitle">{{ totalCount }} utilisateur(s) au total</div>
      </div>
    </div>

    <div class="filters">
      <AppSelect
        v-model="filterAgencyId"
        :options="agencyOptions"
        @update:modelValue="load"
      />
    </div>

    <div v-if="error" class="alert alert-error">⚠ {{ error }}</div>
    <div v-if="loading" class="loading-text">Chargement...</div>
    <div v-else class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>Utilisateur</th>
            <th>Rôle</th>
            <th>Statut</th>
            <th class="hide-mobile">Créé le</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="user in users" :key="user.id">
            <td>
              <div class="user-cell">
                <div class="user-avatar">{{ ((user.firstName?.[0] ?? '') + (user.lastName?.[0] ?? '')).toUpperCase() }}</div>
                <div>
                  <div class="fw-600">{{ user.firstName }} {{ user.lastName }}</div>
                  <div class="text-sm text-muted">{{ user.email }}</div>
                </div>
              </div>
            </td>
            <td>
              <span class="badge" :class="roleInfo(user.role).cls">{{ roleInfo(user.role).label }}</span>
            </td>
            <td>
              <span class="badge" :class="user.isActive ? 'badge-green' : 'badge-red'">
                {{ user.isActive ? 'Actif' : 'Inactif' }}
              </span>
            </td>
            <td class="hide-mobile text-sm text-muted">
              {{ new Date(user.createdAt).toLocaleDateString('fr-FR') }}
            </td>
            <td>
              <button
                class="btn btn-sm"
                :class="user.isActive ? 'btn-danger' : 'btn-secondary'"
                :disabled="togglingId === user.id"
                @click="toggleActive(user)"
              >
                {{ togglingId === user.id ? '...' : (user.isActive ? 'Désactiver' : 'Activer') }}
              </button>
            </td>
          </tr>
          <tr v-if="users.length === 0">
            <td colspan="5">
              <div class="empty-state">
                <div class="empty-state-icon">👥</div>
                <div class="empty-state-text">Aucun utilisateur</div>
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<style scoped>
.user-cell { display: flex; align-items: center; gap: 0.75rem; }
.user-avatar {
  width: 36px; height: 36px; border-radius: 50%;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  color: white; display: flex; align-items: center; justify-content: center;
  font-size: 0.75rem; font-weight: 700; flex-shrink: 0;
}
.fw-600 { font-weight: 600; }
.text-sm { font-size: 0.8rem; }
.text-muted { color: var(--text-3); }
.filters { margin-bottom: 1.25rem; }
.filter-select { width: auto; min-width: 200px; color: var(--text); background: var(--surface); }
</style>
