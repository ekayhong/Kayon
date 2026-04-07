<script setup lang="ts">
import { ref, onMounted, computed, watch } from 'vue'
import { notificationsService } from '@/api/notifications.service'
import { agenciesService } from '@/api/agencies.service'
import { usersService } from '@/api/users.service'
import type { Agency, UserNotification } from '@/types'

const notifications = ref<UserNotification[]>([])
const loading = ref(false)
const error = ref('')
const success = ref('')
const totalCount = ref(0)

const showForm = ref(false)
const sending = ref(false)
const sendError = ref('')
const form = ref({
  title: '',
  message: '',
  type: 'info',
  audience: 'self',
  userIdsText: '',
  agencyQuery: '',
  selectedAgencyIds: [] as string[],
})

const agencies = ref<Agency[]>([])
const agenciesPage = ref(1)
const agenciesPageSize = 50
const agenciesTotalCount = ref(0)
const loadingAgencies = ref(false)
const loadingMoreAgencies = ref(false)
const isLoadingAgencyCount = ref(false)
const estimatedTargetUsers = ref(0)
const agencyListScrollTop = ref(0)
let agencySearchTimer: ReturnType<typeof setTimeout> | null = null
let agencyCountRunId = 0
let agencySearchRunId = 0

const agencyRowHeight = 34
const agencyListViewportHeight = 180
const agencyListOverscan = 6

const typeMap: Record<string, { label: string; cls: string }> = {
  info:    { label: 'Info',         cls: 'badge-blue' },
  success: { label: 'Succès',       cls: 'badge-green' },
  warning: { label: 'Avertissement',cls: 'badge-yellow' },
  error:   { label: 'Erreur',       cls: 'badge-red' },
}

function typeInfo(t: string) {
  return typeMap[t?.toLowerCase()] ?? { label: t, cls: 'badge-gray' }
}

const displayedAgencies = computed(() => agencies.value)

const selectedAgencyEntities = computed(() => {
  const byId = new Map(agencies.value.map((agency) => [agency.id, agency]))
  return form.value.selectedAgencyIds.map((id) => {
    const agency = byId.get(id)
    return {
      id,
      label: agency ? `${agency.code ? `${agency.code} - ` : ''}${agency.legalName}` : id,
    }
  })
})

const virtualStartIndex = computed(() => {
  const start = Math.floor(agencyListScrollTop.value / agencyRowHeight) - agencyListOverscan
  return Math.max(0, start)
})

const virtualEndIndex = computed(() => {
  const visibleCount = Math.ceil(agencyListViewportHeight / agencyRowHeight) + agencyListOverscan * 2
  return Math.min(displayedAgencies.value.length, virtualStartIndex.value + visibleCount)
})

const virtualAgencies = computed(() =>
  displayedAgencies.value.slice(virtualStartIndex.value, virtualEndIndex.value),
)

const virtualTopSpacerHeight = computed(() => virtualStartIndex.value * agencyRowHeight)

const virtualBottomSpacerHeight = computed(
  () => Math.max(0, (displayedAgencies.value.length - virtualEndIndex.value) * agencyRowHeight),
)

const hasMoreAgencies = computed(
  () => agencies.value.length < agenciesTotalCount.value,
)

async function loadAgencies(reset = false) {
  const runId = ++agencySearchRunId
  const query = form.value.agencyQuery.trim()

  if (reset) {
    loadingAgencies.value = true
    agenciesPage.value = 1
  } else {
    loadingMoreAgencies.value = true
  }

  try {
    const response = await agenciesService.getAll(
      agenciesPage.value,
      agenciesPageSize,
      query || undefined,
    )

    if (runId !== agencySearchRunId) {
      return
    }

    if (reset) {
      agencyListScrollTop.value = 0
    }

    agenciesTotalCount.value = response.totalCount

    if (reset) {
      agencies.value = response.items
    } else {
      const merged = new Map<string, Agency>()
      for (const agency of agencies.value) merged.set(agency.id, agency)
      for (const agency of response.items) merged.set(agency.id, agency)
      agencies.value = Array.from(merged.values())
    }
  } finally {
    if (runId === agencySearchRunId) {
      loadingAgencies.value = false
      loadingMoreAgencies.value = false
    }
  }
}

async function loadMoreAgencies() {
  if (loadingMoreAgencies.value || !hasMoreAgencies.value) return
  agenciesPage.value += 1
  await loadAgencies(false)
}

function selectAllFilteredAgencies() {
  const merged = new Set(form.value.selectedAgencyIds)
  for (const agency of displayedAgencies.value) {
    merged.add(agency.id)
  }
  form.value.selectedAgencyIds = Array.from(merged)
}

function clearSelectedAgencies() {
  form.value.selectedAgencyIds = []
}

function removeSelectedAgency(agencyId: string) {
  form.value.selectedAgencyIds = form.value.selectedAgencyIds.filter((id) => id !== agencyId)
}

function onAgencyListScroll(event: Event) {
  const target = event.target as HTMLElement
  agencyListScrollTop.value = target.scrollTop
}

async function refreshEstimatedTargetUsers() {
  if (form.value.audience !== 'agencies') {
    estimatedTargetUsers.value = 0
    isLoadingAgencyCount.value = false
    return
  }

  if (form.value.selectedAgencyIds.length === 0) {
    estimatedTargetUsers.value = 0
    isLoadingAgencyCount.value = false
    return
  }

  const runId = ++agencyCountRunId
  isLoadingAgencyCount.value = true

  try {
    let total = 0
    for (const agencyId of form.value.selectedAgencyIds) {
      const response = await usersService.getByAgency(agencyId, 1, 1)
      total += response.totalCount
    }

    if (runId === agencyCountRunId) {
      estimatedTargetUsers.value = total
    }
  } finally {
    if (runId === agencyCountRunId) {
      isLoadingAgencyCount.value = false
    }
  }
}

async function loadAllUserIdsForAgency(agencyId: string): Promise<string[]> {
  const userIds = new Set<string>()
  let page = 1
  const pageSize = 100

  while (true) {
    const response = await usersService.getByAgency(agencyId, page, pageSize)
    for (const user of response.items) {
      if (user.id) userIds.add(user.id)
    }

    const loaded = page * pageSize
    if (loaded >= response.totalCount || response.items.length === 0) {
      break
    }

    page += 1
  }

  return Array.from(userIds)
}

async function load() {
  loading.value = true; error.value = ''
  try {
    const r = await notificationsService.getAll(1, 50)
    notifications.value = r.items; totalCount.value = r.totalCount
  } catch (e: any) {
    error.value = e.response?.data?.message ?? 'Erreur lors du chargement'
  } finally { loading.value = false }
}

async function send() {
  if (!form.value.title || !form.value.message) { sendError.value = 'Titre et message requis'; return }

  const userIds = form.value.userIdsText
    .split(/[\s,;\n\r]+/)
    .map((v) => v.trim())
    .filter(Boolean)

  if (form.value.audience === 'users' && userIds.length === 0) {
    sendError.value = 'Ajoutez au moins un ID utilisateur pour ce mode de ciblage'
    return
  }

  if (form.value.audience === 'agencies' && form.value.selectedAgencyIds.length === 0) {
    sendError.value = 'Sélectionnez au moins une agence pour ce mode de ciblage'
    return
  }

  sending.value = true; sendError.value = ''
  try {
    if (form.value.audience === 'self') {
      await notificationsService.create({
        title: form.value.title,
        message: form.value.message,
        type: form.value.type,
      })
      success.value = 'Notification envoyée à votre compte'
    } else {
      let targetedUserIds: string[] | undefined = userIds

      if (form.value.audience === 'agencies') {
        const ids = new Set<string>()
        for (const agencyId of form.value.selectedAgencyIds) {
          const agencyUserIds = await loadAllUserIdsForAgency(agencyId)
          for (const id of agencyUserIds) ids.add(id)
        }
        targetedUserIds = Array.from(ids)

        if (targetedUserIds.length === 0) {
          sendError.value = 'Aucun utilisateur actif trouvé dans les agences sélectionnées'
          sending.value = false
          return
        }
      }

      const result = await notificationsService.dispatch({
        title: form.value.title,
        message: form.value.message,
        type: form.value.type,
        sendToAll: form.value.audience === 'all',
        userIds: form.value.audience === 'all' ? undefined : targetedUserIds,
      })

      success.value = `Diffusion terminée: ${result.createdCount} envoyée(s), ${result.skippedCount} ignorée(s)`
    }

    form.value = {
      title: '',
      message: '',
      type: 'info',
      audience: 'self',
      userIdsText: '',
      agencyQuery: '',
      selectedAgencyIds: [],
    }
    showForm.value = false
    await load()
    setTimeout(() => success.value = '', 4000)
  } catch (e: any) {
    sendError.value = e.response?.data?.message ?? "Erreur lors de l'envoi"
  } finally { sending.value = false }
}

onMounted(async () => {
  await Promise.all([load(), loadAgencies(true)])
})

watch(
  () => form.value.agencyQuery,
  () => {
    if (agencySearchTimer) {
      clearTimeout(agencySearchTimer)
    }

    agencySearchTimer = setTimeout(() => {
      loadAgencies(true)
    }, 250)
  },
)

watch(
  () => [form.value.audience, ...form.value.selectedAgencyIds],
  () => {
    refreshEstimatedTargetUsers()
  },
)
</script>

<template>
  <div>
    <div class="page-header">
      <div>
        <div class="page-title">Notifications</div>
        <div class="page-subtitle">{{ totalCount }} notification(s) au total</div>
      </div>
      <button class="btn btn-primary" @click="showForm = !showForm">
        {{ showForm ? 'Annuler' : '+ Envoyer une notification' }}
      </button>
    </div>

    <div v-if="success" class="alert alert-success">✓ {{ success }}</div>
    <div v-if="error" class="alert alert-error">⚠ {{ error }}</div>

    <!-- Formulaire envoi -->
    <div v-if="showForm" class="card" style="padding:1.5rem;margin-bottom:1.5rem;">
      <h3 style="margin-bottom:1.25rem;">Nouvelle notification</h3>
      <div v-if="sendError" class="alert alert-error">⚠ {{ sendError }}</div>
      <div class="form-group" style="margin-bottom:1rem;">
        <label class="form-label">Titre *</label>
        <input v-model="form.title" class="form-input" type="text" placeholder="Titre de la notification" />
      </div>
      <div class="form-group" style="margin-bottom:1rem;">
        <label class="form-label">Message *</label>
        <textarea v-model="form.message" class="form-input" rows="3" placeholder="Contenu du message"></textarea>
      </div>
      <div class="form-group" style="margin-bottom:1.25rem;">
        <label class="form-label">Type</label>
        <select v-model="form.type" class="form-input">
          <option value="info">Info</option>
          <option value="success">Succès</option>
          <option value="warning">Avertissement</option>
          <option value="error">Erreur</option>
        </select>
      </div>
      <div class="form-group" style="margin-bottom:1rem;">
        <label class="form-label">Audience</label>
        <select v-model="form.audience" class="form-input">
          <option value="self">Moi uniquement (test)</option>
          <option value="all">Tous les utilisateurs</option>
          <option value="users">Un ou plusieurs utilisateurs</option>
          <option value="agencies">Par agence</option>
        </select>
      </div>
      <div v-if="form.audience === 'users'" class="form-group" style="margin-bottom:1.25rem;">
        <label class="form-label">IDs utilisateurs ciblés</label>
        <textarea
          v-model="form.userIdsText"
          class="form-input"
          rows="3"
          placeholder="Collez les IDs séparés par virgule, espace ou retour ligne"
        ></textarea>
      </div>
      <div v-if="form.audience === 'agencies'" class="form-group" style="margin-bottom:1.25rem;">
        <label class="form-label">Recherche agence (code ou nom)</label>
        <input
          v-model="form.agencyQuery"
          class="form-input"
          type="text"
          placeholder="Ex: K7XQ ou Nom de l'agence"
          style="margin-bottom:0.75rem;"
        />
        <div style="display:flex;gap:0.5rem;margin-bottom:0.5rem;">
          <button type="button" class="btn btn-secondary btn-sm" @click="selectAllFilteredAgencies">
            Tout sélectionner (liste chargée)
          </button>
          <button type="button" class="btn btn-secondary btn-sm" @click="clearSelectedAgencies">
            Tout désélectionner
          </button>
        </div>
        <div style="color:var(--text-3);font-size:0.85rem;margin-bottom:0.5rem;">
          {{ agencies.length }} / {{ agenciesTotalCount }} agences affichées
        </div>
        <div v-if="selectedAgencyEntities.length > 0" style="display:flex;flex-wrap:wrap;gap:0.4rem;margin-bottom:0.5rem;">
          <span
            v-for="agency in selectedAgencyEntities"
            :key="agency.id"
            style="display:inline-flex;align-items:center;gap:0.4rem;background:var(--surface-2);border:1px solid var(--border);border-radius:999px;padding:0.2rem 0.55rem;font-size:0.8rem;"
          >
            {{ agency.label }}
            <button
              type="button"
              class="btn btn-ghost btn-sm"
              style="padding:0 0.25rem;line-height:1;"
              @click="removeSelectedAgency(agency.id)"
            >
              ×
            </button>
          </span>
        </div>
        <div
          style="max-height:180px;overflow:auto;border:1px solid var(--border);border-radius:8px;padding:0.5rem;"
          @scroll="onAgencyListScroll"
        >
          <div :style="{ height: `${virtualTopSpacerHeight}px` }"></div>
          <label
            v-for="agency in virtualAgencies"
            :key="agency.id"
            style="display:flex;align-items:center;gap:0.5rem;padding:0.25rem 0;cursor:pointer;"
          >
            <input v-model="form.selectedAgencyIds" type="checkbox" :value="agency.id" />
            <span>
              {{ agency.code ? `${agency.code} - ` : '' }}{{ agency.legalName }}
            </span>
          </label>
          <div :style="{ height: `${virtualBottomSpacerHeight}px` }"></div>
          <div v-if="loadingAgencies" style="color:var(--text-3);padding:0.25rem 0;">
            Chargement des agences...
          </div>
          <div v-else-if="displayedAgencies.length === 0" style="color:var(--text-3);padding:0.25rem 0;">
            Aucune agence trouvée
          </div>
        </div>
        <div v-if="hasMoreAgencies" style="margin-top:0.5rem;">
          <button
            type="button"
            class="btn btn-secondary btn-sm"
            :disabled="loadingMoreAgencies"
            @click="loadMoreAgencies"
          >
            {{ loadingMoreAgencies ? 'Chargement...' : 'Charger plus d\'agences' }}
          </button>
        </div>
        <div style="margin-top:0.5rem;color:var(--text-2);font-size:0.9rem;">
          <span v-if="isLoadingAgencyCount">Calcul de la cible en cours...</span>
          <span v-else>Utilisateurs ciblés estimés: {{ estimatedTargetUsers }}</span>
        </div>
      </div>
      <button class="btn btn-primary" @click="send" :disabled="sending">
        {{ sending ? 'Envoi...' : 'Envoyer' }}
      </button>
    </div>

    <div v-if="loading" class="loading-text">Chargement...</div>
    <div v-else class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>Type</th>
            <th>Titre</th>
            <th>Message</th>
            <th class="hide-mobile">Lu</th>
            <th class="hide-mobile">Date</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="notif in notifications" :key="notif.id">
            <td>
              <span class="badge" :class="typeInfo(notif.type).cls">{{ typeInfo(notif.type).label }}</span>
            </td>
            <td style="font-weight:600;">{{ notif.title }}</td>
            <td class="notif-msg">{{ notif.message }}</td>
            <td class="hide-mobile">
              <span class="badge" :class="notif.isRead ? 'badge-green' : 'badge-blue'">
                {{ notif.isRead ? 'Lu' : 'Non lu' }}
              </span>
            </td>
            <td class="hide-mobile" style="color:var(--text-3);font-size:0.8rem;">
              {{ new Date(notif.createdAt).toLocaleString('fr-FR') }}
            </td>
          </tr>
          <tr v-if="notifications.length === 0">
            <td colspan="5">
              <div class="empty-state">
                <div class="empty-state-icon">🔔</div>
                <div class="empty-state-text">Aucune notification</div>
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<style scoped>
.notif-msg {
  max-width: 280px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  color: var(--text-2);
}
</style>
