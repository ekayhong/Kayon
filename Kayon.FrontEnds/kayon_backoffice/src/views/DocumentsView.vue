<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { documentsService } from '@/api/documents.service'
import type { DocumentTemplate } from '@/types'

const templates = ref<DocumentTemplate[]>([])
const loading = ref(false)
const error = ref('')
const filterGlobal = ref<'' | 'true' | 'false'>('')
const filterCategory = ref('')

const showUpload = ref(false)
const uploading = ref(false)
const uploadError = ref('')
const uploadForm = ref({
  name: '',
  description: '',
  type: 'Mandat',
  category: 'Mandats',
  propertyType: '',
  transactionType: '',
})
const htmlFile = ref<File | null>(null)

const deleteTarget = ref<DocumentTemplate | null>(null)
const deleting = ref(false)

const editTarget = ref<DocumentTemplate | null>(null)
const savingEdit = ref(false)
const editError = ref('')
const editForm = ref({
  name: '',
  description: '',
  type: '',
  category: '',
  propertyType: '',
  transactionType: '',
})
const editHtmlFile = ref<File | null>(null)

const propertyTypeOptions = [
  { value: '', label: 'Tous les types de biens' },
  { value: 'Apartment', label: 'Appartement' },
  { value: 'House', label: 'Maison' },
  { value: 'Land', label: 'Terrain' },
  { value: 'Commercial', label: 'Commerce' },
  { value: 'Parking', label: 'Parking' },
  { value: 'Building', label: 'Immeuble' },
  { value: 'Office', label: 'Bureau' },
  { value: 'Other', label: 'Autre' },
]

const transactionTypeOptions = [
  { value: '', label: 'Toutes les transactions' },
  { value: 'Sale', label: 'Vente' },
  { value: 'Rental', label: 'Location' },
  { value: 'LifeAnnuity', label: 'Viager' },
  { value: 'BareOwnership', label: 'Nue-propriete' },
  { value: 'UsufructSale', label: 'Vente d\'usufruit' },
]

const categories = computed(() => {
  const cats = new Set(templates.value.map((t) => t.category).filter(Boolean))
  return Array.from(cats)
})

const filtered = computed(() =>
  templates.value.filter((t) => {
    if (filterGlobal.value === 'true' && !t.isGlobal) return false
    if (filterGlobal.value === 'false' && t.isGlobal) return false
    if (filterCategory.value && t.category !== filterCategory.value) return false
    return true
  })
)

async function load() {
  loading.value = true; error.value = ''
  try {
    templates.value = await documentsService.getTemplates()
  } catch (e: any) {
    error.value = e.response?.data?.message ?? 'Erreur de chargement (service documents indisponible ?)'
  } finally { loading.value = false }
}

function onFileChange(e: Event) {
  htmlFile.value = (e.target as HTMLInputElement).files?.[0] ?? null
}

async function upload() {
  if (!htmlFile.value) { uploadError.value = 'Sélectionnez un fichier HTML'; return }
  if (!uploadForm.value.name) { uploadError.value = 'Nom requis'; return }
  uploading.value = true; uploadError.value = ''
  try {
    const fd = new FormData()
    fd.append('name', uploadForm.value.name)
    fd.append('description', uploadForm.value.description)
    fd.append('type', uploadForm.value.type)
    fd.append('category', uploadForm.value.category)
    if (uploadForm.value.propertyType) fd.append('propertyType', uploadForm.value.propertyType)
    if (uploadForm.value.transactionType) fd.append('transactionType', uploadForm.value.transactionType)
    fd.append('htmlFile', htmlFile.value)
    await documentsService.uploadTemplate(fd)
    showUpload.value = false
    htmlFile.value = null
    uploadForm.value = {
      name: '',
      description: '',
      type: 'Mandat',
      category: 'Mandats',
      propertyType: '',
      transactionType: '',
    }
    await load()
  } catch (e: any) {
    uploadError.value = e.response?.data?.message ?? "Erreur lors de l'upload"
  } finally { uploading.value = false }
}

async function confirmDelete() {
  if (!deleteTarget.value) return
  deleting.value = true
  try {
    await documentsService.deleteTemplate(deleteTarget.value.id)
    deleteTarget.value = null
    await load()
  } catch (e: any) {
    error.value = e.response?.data?.message ?? 'Erreur lors de la suppression'
    deleteTarget.value = null
  } finally { deleting.value = false }
}

function openEdit(template: DocumentTemplate) {
  editTarget.value = template
  editError.value = ''
  editHtmlFile.value = null
  editForm.value = {
    name: template.name,
    description: template.description ?? '',
    type: template.type,
    category: template.category,
    propertyType: template.propertyType ?? '',
    transactionType: template.transactionType ?? '',
  }
}

function onEditFileChange(e: Event) {
  editHtmlFile.value = (e.target as HTMLInputElement).files?.[0] ?? null
}

async function saveEdit() {
  if (!editTarget.value) return
  if (!editForm.value.name.trim()) { editError.value = 'Nom requis'; return }
  if (!editForm.value.type.trim()) { editError.value = 'Type requis'; return }
  if (!editForm.value.category.trim()) { editError.value = 'Catégorie requise'; return }

  savingEdit.value = true
  editError.value = ''
  try {
    await documentsService.updateTemplate(editTarget.value.id, {
      name: editForm.value.name.trim(),
      description: editForm.value.description.trim() || undefined,
      type: editForm.value.type.trim(),
      category: editForm.value.category.trim(),
      propertyType: editForm.value.propertyType || undefined,
      transactionType: editForm.value.transactionType || undefined,
    })

    if (editHtmlFile.value) {
      const lower = editHtmlFile.value.name.toLowerCase()
      if (!lower.endsWith('.html') && !lower.endsWith('.htm')) {
        editError.value = 'Le fichier doit etre un HTML (.html ou .htm)'
        return
      }
      if (editHtmlFile.value.size > 500 * 1024) {
        editError.value = 'Le fichier HTML doit faire moins de 500 KB'
        return
      }

      await documentsService.updateTemplateHtml(editTarget.value.id, editHtmlFile.value)
    }

    editTarget.value = null
    editHtmlFile.value = null
    await load()
  } catch (e: any) {
    editError.value = e.response?.data?.message ?? 'Erreur lors de la modification'
  } finally {
    savingEdit.value = false
  }
}

function formatSize(bytes?: number) {
  if (!bytes) return '—'
  return bytes < 1024 ? `${bytes} B` : `${(bytes / 1024).toFixed(1)} KB`
}

onMounted(load)
</script>

<template>
  <div>
    <div class="page-header">
      <div>
        <div class="page-title">Templates Documents</div>
        <div class="page-subtitle">{{ filtered.length }} template(s)</div>
      </div>
      <button class="btn btn-primary" @click="showUpload = !showUpload">
        {{ showUpload ? 'Annuler' : '+ Upload HTML' }}
      </button>
    </div>

    <div v-if="error" class="alert alert-error">⚠ {{ error }}</div>

    <!-- Formulaire upload -->
    <div v-if="showUpload" class="card" style="padding:1.5rem;margin-bottom:1.5rem;">
      <h3 style="margin-bottom:1.25rem;">Nouveau template HTML</h3>
      <div v-if="uploadError" class="alert alert-error">⚠ {{ uploadError }}</div>
      <div class="form-row">
        <div class="form-group">
          <label class="form-label">Nom *</label>
          <input v-model="uploadForm.name" class="form-input" type="text" placeholder="Nom du template" />
        </div>
        <div class="form-group">
          <label class="form-label">Type</label>
          <input v-model="uploadForm.type" class="form-input" type="text" placeholder="Mandat, Compromis..." />
        </div>
      </div>
      <div class="form-row" style="margin-top:1rem;">
        <div class="form-group">
          <label class="form-label">Catégorie</label>
          <input v-model="uploadForm.category" class="form-input" type="text" placeholder="Mandats, Compromis..." />
        </div>
        <div class="form-group">
          <label class="form-label">Description</label>
          <input v-model="uploadForm.description" class="form-input" type="text" placeholder="Description optionnelle" />
        </div>
      </div>
      <div class="form-row" style="margin-top:1rem;">
        <div class="form-group">
          <label class="form-label">Type de bien (optionnel)</label>
          <select v-model="uploadForm.propertyType" class="form-input">
            <option v-for="opt in propertyTypeOptions" :key="opt.value || 'all-property'" :value="opt.value">
              {{ opt.label }}
            </option>
          </select>
        </div>
        <div class="form-group">
          <label class="form-label">Type de transaction (optionnel)</label>
          <select v-model="uploadForm.transactionType" class="form-input">
            <option v-for="opt in transactionTypeOptions" :key="opt.value || 'all-transaction'" :value="opt.value">
              {{ opt.label }}
            </option>
          </select>
        </div>
      </div>
      <div class="form-group" style="margin-top:1rem;margin-bottom:1.25rem;">
        <label class="form-label">Fichier HTML *</label>
        <input type="file" accept=".html,.htm" @change="onFileChange" class="form-input" />
        <span v-if="htmlFile" style="font-size:0.8rem;color:var(--text-3);">
          {{ htmlFile.name }} ({{ formatSize(htmlFile.size) }})
        </span>
      </div>
      <button class="btn btn-primary" @click="upload" :disabled="uploading">
        {{ uploading ? 'Upload...' : 'Uploader' }}
      </button>
    </div>

    <!-- Filtres -->
    <div class="filters">
      <select v-model="filterGlobal" class="form-input filter-select">
        <option value="">Tous</option>
        <option value="true">Globaux uniquement</option>
        <option value="false">Agence uniquement</option>
      </select>
      <select v-model="filterCategory" class="form-input filter-select">
        <option value="">Toutes catégories</option>
        <option v-for="cat in categories" :key="cat" :value="cat">{{ cat }}</option>
      </select>
    </div>

    <div v-if="loading" class="loading-text">Chargement...</div>
    <div v-else class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>Nom</th>
            <th>Type</th>
            <th class="hide-mobile">Catégorie</th>
            <th>Portée</th>
            <th class="hide-mobile">Taille</th>
            <th class="hide-mobile">Créé le</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="tpl in filtered" :key="tpl.id">
            <td style="font-weight:600;">{{ tpl.name }}</td>
            <td style="color:var(--text-2);">{{ tpl.type }}</td>
            <td class="hide-mobile" style="color:var(--text-2);">{{ tpl.category }}</td>
            <td>
              <span class="badge" :class="tpl.isGlobal ? 'badge-green' : 'badge-blue'">
                {{ tpl.isGlobal ? 'Global' : 'Agence' }}
              </span>
            </td>
            <td class="hide-mobile" style="color:var(--text-3);font-size:0.8rem;">{{ formatSize(tpl.fileSize) }}</td>
            <td class="hide-mobile" style="color:var(--text-3);font-size:0.8rem;">
              {{ new Date(tpl.createdAt).toLocaleDateString('fr-FR') }}
            </td>
            <td>
              <button class="btn btn-sm" style="margin-right:0.5rem;" @click="openEdit(tpl)">Modifier</button>
              <button class="btn btn-sm btn-danger" @click="deleteTarget = tpl">Supprimer</button>
            </td>
          </tr>
          <tr v-if="filtered.length === 0">
            <td colspan="7">
              <div class="empty-state">
                <div class="empty-state-icon">📄</div>
                <div class="empty-state-text">Aucun template trouvé</div>
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Modal confirmation suppression -->
    <div v-if="deleteTarget" class="overlay" @click.self="deleteTarget = null">
      <div class="modal modal-sm">
        <div class="modal-header">
          <h3>Confirmer la suppression</h3>
          <button class="btn btn-ghost btn-icon" @click="deleteTarget = null">✕</button>
        </div>
        <p style="color:var(--text-2);font-size:0.875rem;">
          Supprimer le template <strong>{{ deleteTarget.name }}</strong> ? Cette action est irréversible.
        </p>
        <div class="modal-footer">
          <button class="btn btn-secondary" @click="deleteTarget = null" :disabled="deleting">Annuler</button>
          <button class="btn btn-danger" @click="confirmDelete" :disabled="deleting">
            {{ deleting ? 'Suppression...' : 'Supprimer' }}
          </button>
        </div>
      </div>
    </div>

    <!-- Modal édition -->
    <div v-if="editTarget" class="overlay" @click.self="editTarget = null">
      <div class="modal modal-sm">
        <div class="modal-header">
          <h3>Modifier le template</h3>
          <button class="btn btn-ghost btn-icon" @click="editTarget = null">✕</button>
        </div>
        <div v-if="editError" class="alert alert-error" style="margin-bottom:0.75rem;">⚠ {{ editError }}</div>
        <div class="form-group" style="margin-bottom:0.75rem;">
          <label class="form-label">Nom *</label>
          <input v-model="editForm.name" class="form-input" type="text" />
        </div>
        <div class="form-group" style="margin-bottom:0.75rem;">
          <label class="form-label">Type *</label>
          <input v-model="editForm.type" class="form-input" type="text" />
        </div>
        <div class="form-group" style="margin-bottom:0.75rem;">
          <label class="form-label">Catégorie *</label>
          <input v-model="editForm.category" class="form-input" type="text" />
        </div>
        <div class="form-group" style="margin-bottom:0.75rem;">
          <label class="form-label">Type de bien (optionnel)</label>
          <select v-model="editForm.propertyType" class="form-input">
            <option v-for="opt in propertyTypeOptions" :key="`edit-${opt.value || 'all-property'}`" :value="opt.value">
              {{ opt.label }}
            </option>
          </select>
        </div>
        <div class="form-group" style="margin-bottom:0.75rem;">
          <label class="form-label">Type de transaction (optionnel)</label>
          <select v-model="editForm.transactionType" class="form-input">
            <option v-for="opt in transactionTypeOptions" :key="`edit-${opt.value || 'all-transaction'}`" :value="opt.value">
              {{ opt.label }}
            </option>
          </select>
        </div>
        <div class="form-group">
          <label class="form-label">Description</label>
          <input v-model="editForm.description" class="form-input" type="text" />
        </div>
        <div class="form-group" style="margin-top:0.75rem;">
          <label class="form-label">Remplacer le fichier HTML (optionnel)</label>
          <input type="file" accept=".html,.htm" @change="onEditFileChange" class="form-input" />
          <span v-if="editHtmlFile" style="font-size:0.8rem;color:var(--text-3);">
            {{ editHtmlFile.name }} ({{ formatSize(editHtmlFile.size) }})
          </span>
        </div>
        <div class="modal-footer">
          <button class="btn btn-secondary" @click="editTarget = null" :disabled="savingEdit">Annuler</button>
          <button class="btn btn-primary" @click="saveEdit" :disabled="savingEdit">
            {{ savingEdit ? 'Enregistrement...' : 'Enregistrer' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.filters {
  display: flex;
  gap: 0.75rem;
  align-items: center;
  margin-bottom: 1.5rem;
  flex-wrap: wrap;
}
.filter-select { width: auto; }
.form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; }
@media (max-width: 600px) { .form-row { grid-template-columns: 1fr; } }
</style>
