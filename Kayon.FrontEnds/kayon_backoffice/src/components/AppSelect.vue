<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'

interface Option {
  value: string
  label: string
}

const props = defineProps<{
  modelValue: string
  options: Option[]
  placeholder?: string
}>()

const emit = defineEmits<{ 'update:modelValue': [value: string] }>()

const open = ref(false)
const container = ref<HTMLElement | null>(null)

const selected = computed(() =>
  props.options.find(o => o.value === props.modelValue)
)

function select(value: string) {
  emit('update:modelValue', value)
  open.value = false
}

function onClickOutside(e: MouseEvent) {
  if (container.value && !container.value.contains(e.target as Node))
    open.value = false
}

onMounted(() => document.addEventListener('mousedown', onClickOutside))
onUnmounted(() => document.removeEventListener('mousedown', onClickOutside))
</script>

<template>
  <div class="app-select" ref="container">
    <button type="button" class="app-select-trigger" @click="open = !open">
      <span class="app-select-value">{{ selected?.label ?? placeholder ?? 'Sélectionner...' }}</span>
      <span class="app-select-arrow" :class="{ rotated: open }">▾</span>
    </button>
    <div v-if="open" class="app-select-dropdown">
      <div
        v-for="opt in options"
        :key="opt.value"
        class="app-select-option"
        :class="{ active: opt.value === modelValue }"
        @mousedown.prevent="select(opt.value)"
      >
        {{ opt.label }}
      </div>
    </div>
  </div>
</template>

<style scoped>
.app-select {
  position: relative;
  min-width: 200px;
}
.app-select-trigger {
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.5rem;
  padding: 0.55rem 0.75rem;
  border: 1px solid var(--border-strong);
  border-radius: var(--radius-sm);
  background: var(--surface);
  color: var(--text);
  font-size: 0.875rem;
  cursor: pointer;
  text-align: left;
  transition: border-color 0.15s, box-shadow 0.15s;
}
.app-select-trigger:focus,
.app-select-trigger:focus-visible {
  outline: none;
  border-color: var(--primary);
  box-shadow: 0 0 0 3px rgba(99,102,241,0.15);
}
.app-select-arrow {
  font-size: 0.75rem;
  color: var(--text-3);
  transition: transform 0.15s;
  flex-shrink: 0;
}
.app-select-arrow.rotated { transform: rotate(180deg); }
.app-select-value {
  flex: 1;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.app-select-dropdown {
  position: absolute;
  top: calc(100% + 4px);
  left: 0;
  right: 0;
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: var(--radius-sm);
  box-shadow: var(--shadow);
  z-index: 50;
  max-height: 240px;
  overflow-y: auto;
}
.app-select-option {
  padding: 0.55rem 0.75rem;
  font-size: 0.875rem;
  color: var(--text);
  cursor: pointer;
  transition: background 0.1s;
}
.app-select-option:hover { background: var(--surface-2); }
.app-select-option.active {
  background: var(--primary-light);
  color: var(--primary-dark);
  font-weight: 500;
}
</style>
