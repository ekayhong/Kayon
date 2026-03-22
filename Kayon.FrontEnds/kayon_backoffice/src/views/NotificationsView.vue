<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { notificationsService } from '@/api/notifications.service'
import type { UserNotification } from '@/types'

const notifications = ref<UserNotification[]>([])
const loading = ref(false)
const error = ref('')
const success = ref('')
const totalCount = ref(0)

const showForm = ref(false)
const sending = ref(false)
const sendError = ref('')
const form = ref({ title: '', message: '', type: 'info' })

const typeMap: Record<string, { label: string; cls: string }> = {
  info:    { label: 'Info',         cls: 'badge-blue' },
  success: { label: 'Succès',       cls: 'badge-green' },
  warning: { label: 'Avertissement',cls: 'badge-yellow' },
  error:   { label: 'Erreur',       cls: 'badge-red' },
}

function typeInfo(t: string) {
  return typeMap[t?.toLowerCase()] ?? { label: t, cls: 'badge-gray' }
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
  sending.value = true; sendError.value = ''
  try {
    await notificationsService.create(form.value)
    success.value = 'Notification envoyée avec succès'
    form.value = { title: '', message: '', type: 'info' }
    showForm.value = false
    await load()
    setTimeout(() => success.value = '', 4000)
  } catch (e: any) {
    sendError.value = e.response?.data?.message ?? "Erreur lors de l'envoi"
  } finally { sending.value = false }
}

onMounted(load)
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
