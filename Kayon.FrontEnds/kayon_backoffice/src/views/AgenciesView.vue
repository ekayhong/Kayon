<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { agenciesService } from '@/api/agencies.service'
import type { Agency } from '@/types'

const agencies = ref<Agency[]>([])
const loading = ref(false)
const error = ref('')
const success = ref('')

// Modal create/edit
const showModal = ref(false)
const saving = ref(false)
const editTarget = ref<Agency | null>(null)
const form = ref({ legalName: '', email: '', phone: '', establishmentId: '', brandColor: '#6366f1' })

// Modal delete
const deleteTarget = ref<Agency | null>(null)
const deleting = ref(false)

async function load() {
  loading.value = true; error.value = ''
  try {
    const r = await agenciesService.getAll()
    agencies.value = r.items
  } catch (e: any) {
    error.value = e.response?.data?.message ?? 'Erreur de chargement'
  } finally { loading.value = false }
}

function openCreate() {
  editTarget.value = null
  form.value = { legalName: '', email: '', phone: '', establishmentId: '', brandColor: '#6366f1' }
  showModal.value = true
}

function openEdit(agency: Agency) {
  editTarget.value = agency
  form.value = {
    legalName: agency.legalName,
    email: agency.email ?? '',
    phone: agency.phone ?? '',
    establishmentId: agency.establishmentId ?? '',
    brandColor: agency.brandColor ?? '#6366f1',
  }
  showModal.value = true
}

async function save() {
  if (!form.value.legalName) { error.value = 'Le nom est requis'; return }
  saving.value = true; error.value = ''
  try {
    if (editTarget.value) {
      await agenciesService.update(editTarget.value.id, form.value)
      success.value = 'Agence mise à jour'
    } else {
      await agenciesService.create(form.value)
      success.value = 'Agence créée'
    }
    showModal.value = false
    await load()
    setTimeout(() => success.value = '', 4000)
  } catch (e: any) {
    error.value = e.response?.data?.message ?? 'Erreur lors de la sauvegarde'
  } finally { saving.value = false }
}

async function confirmDelete() {
  if (!deleteTarget.value) return
  deleting.value = true
  try {
    await agenciesService.delete(deleteTarget.value.id)
    deleteTarget.value = null
    await load()
  } catch (e: any) {
    error.value = e.response?.data?.message ?? 'Erreur lors de la suppression'
    deleteTarget.value = null
  } finally { deleting.value = false }
}

onMounted(load)
</script>

<template>
  <div>
    <div class="page-header">
      <div>
        <div class="page-title">Agences</div>
        <div class="page-subtitle">{{ agencies.length }} agence(s) au total</div>
      </div>
      <button class="btn btn-primary" @click="openCreate">+ Nouvelle agence</button>
    </div>

    <div v-if="success" class="alert alert-success">✓ {{ success }}</div>
    <div v-if="error && !showModal" class="alert alert-error">⚠ {{ error }}</div>

    <div v-if="loading" class="loading-text">Chargement...</div>
    <div v-else class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>Agence</th>
            <th class="hide-mobile">Email</th>
            <th class="hide-mobile">Téléphone</th>
            <th class="hide-mobile">SIRET</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="agency in agencies" :key="agency.id">
            <td>
              <div class="agency-cell">
                <div class="agency-color" :style="{ background: agency.brandColor ?? '#6366f1' }"></div>
                <span style="font-weight:600;">{{ agency.legalName }}</span>
              </div>
            </td>
            <td class="hide-mobile" style="color:var(--text-2);">{{ agency.email ?? '—' }}</td>
            <td class="hide-mobile" style="color:var(--text-2);">{{ agency.phone ?? '—' }}</td>
            <td class="hide-mobile" style="color:var(--text-3);font-size:0.8rem;">{{ agency.establishmentId ?? '—' }}</td>
            <td>
              <div class="row-actions">
                <button class="btn btn-sm btn-secondary" @click="openEdit(agency)">Modifier</button>
                <button class="btn btn-sm btn-danger" @click="deleteTarget = agency">Supprimer</button>
              </div>
            </td>
          </tr>
          <tr v-if="agencies.length === 0">
            <td colspan="5">
              <div class="empty-state">
                <div class="empty-state-icon">🏢</div>
                <div class="empty-state-text">Aucune agence</div>
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Modal create/edit -->
    <div v-if="showModal" class="overlay" @click.self="showModal = false">
      <div class="modal">
        <div class="modal-header">
          <h3>{{ editTarget ? 'Modifier l\'agence' : 'Nouvelle agence' }}</h3>
          <button class="btn btn-ghost btn-icon" @click="showModal = false">✕</button>
        </div>
        <div v-if="error" class="alert alert-error">⚠ {{ error }}</div>
        <div class="form-group" style="margin-bottom:1rem;">
          <label class="form-label">Raison sociale *</label>
          <input v-model="form.legalName" class="form-input" type="text" placeholder="Nom de l'agence" />
        </div>
        <div class="form-group" style="margin-bottom:1rem;">
          <label class="form-label">Email</label>
          <input v-model="form.email" class="form-input" type="email" placeholder="contact@agence.fr" />
        </div>
        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Téléphone</label>
            <input v-model="form.phone" class="form-input" type="text" placeholder="0600000000" />
          </div>
          <div class="form-group">
            <label class="form-label">SIRET</label>
            <input v-model="form.establishmentId" class="form-input" type="text" placeholder="12345678900000" />
          </div>
        </div>
        <div class="form-group" style="margin-top:1rem;">
          <label class="form-label">Couleur de marque</label>
          <div class="color-row">
            <input v-model="form.brandColor" class="form-input" type="text" placeholder="#6366f1" style="flex:1;" />
            <input v-model="form.brandColor" type="color" class="color-picker" />
          </div>
        </div>
        <div class="modal-footer">
          <button class="btn btn-secondary" @click="showModal = false" :disabled="saving">Annuler</button>
          <button class="btn btn-primary" @click="save" :disabled="saving">
            {{ saving ? 'Sauvegarde...' : (editTarget ? 'Mettre à jour' : 'Créer') }}
          </button>
        </div>
      </div>
    </div>

    <!-- Modal delete -->
    <div v-if="deleteTarget" class="overlay" @click.self="deleteTarget = null">
      <div class="modal modal-sm">
        <div class="modal-header">
          <h3>Confirmer la suppression</h3>
          <button class="btn btn-ghost btn-icon" @click="deleteTarget = null">✕</button>
        </div>
        <p style="color:var(--text-2);font-size:0.875rem;">
          Supprimer l'agence <strong>{{ deleteTarget.legalName }}</strong> ? Cette action est irréversible.
        </p>
        <div class="modal-footer">
          <button class="btn btn-secondary" @click="deleteTarget = null" :disabled="deleting">Annuler</button>
          <button class="btn btn-danger" @click="confirmDelete" :disabled="deleting">
            {{ deleting ? 'Suppression...' : 'Supprimer' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.agency-cell { display: flex; align-items: center; gap: 0.75rem; }
.agency-color { width: 12px; height: 12px; border-radius: 50%; flex-shrink: 0; }
.row-actions { display: flex; gap: 0.5rem; }
.form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; margin-bottom: 1rem; }
.color-row { display: flex; align-items: center; gap: 0.75rem; }
.color-picker {
  width: 40px; height: 36px;
  border: 1px solid var(--border-strong);
  border-radius: var(--radius-sm);
  padding: 2px; cursor: pointer;
  background: none;
}
@media (max-width: 600px) { .form-row { grid-template-columns: 1fr; } }
</style>
