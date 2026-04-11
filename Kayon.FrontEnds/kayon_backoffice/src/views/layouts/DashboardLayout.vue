<script setup lang="ts">
import { ref, computed } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useAuthStore } from '@/stores/auth.store'

const router = useRouter()
const route = useRoute()
const auth = useAuthStore()

const sidebarOpen = ref(true)
const mobileOpen = ref(false)

const navItems = [
  { to: '/', name: 'dashboard', label: 'Dashboard', icon: '▦' },
  { to: '/agencies', name: 'agencies', label: 'Agences', icon: '⊞' },
  { to: '/users', name: 'users', label: 'Utilisateurs', icon: '◉' },
  { to: '/notifications', name: 'notifications', label: 'Notifications', icon: '◎' },
  { to: '/donations', name: 'donations', label: 'Dons', icon: '◈' },
  { to: '/documents', name: 'documents', label: 'Documents', icon: '◧' },
  { to: '/monitoring', name: 'monitoring', label: 'Monitoring', icon: '⬡' },
  { to: '/address-ops', name: 'address-ops', label: 'Address Ops', icon: '⌖' },
  { to: '/logs', name: 'logs', label: 'Logs', icon: '≡' },
]

const pageTitle = computed(() => {
  const item = navItems.find((n) => n.name === route.name)
  return item?.label ?? 'Kayon Admin'
})

const userInitials = computed(() => {
  const f = auth.user?.firstName?.[0] ?? ''
  const l = auth.user?.lastName?.[0] ?? ''
  return (f + l).toUpperCase() || 'KA'
})

async function handleLogout() {
  await auth.logout()
  router.push({ name: 'login' })
}
</script>

<template>
  <div class="app-layout" :class="{ 'sidebar-collapsed': !sidebarOpen }">

    <!-- Mobile overlay -->
    <div v-if="mobileOpen" class="mobile-overlay" @click="mobileOpen = false"></div>

    <!-- Sidebar -->
    <aside class="sidebar" :class="{ 'mobile-open': mobileOpen }">
      <!-- Logo -->
      <div class="sidebar-logo">
        <div class="logo-icon">K</div>
        <span class="logo-text">Kayon</span>
        <button class="sidebar-toggle hide-mobile" @click="sidebarOpen = !sidebarOpen" title="Réduire">
          {{ sidebarOpen ? '◀' : '▶' }}
        </button>
      </div>

      <!-- Nav -->
      <nav class="sidebar-nav">
        <RouterLink
          v-for="item in navItems"
          :key="item.name"
          :to="item.to"
          class="nav-item"
          :class="{ active: route.name === item.name }"
          @click="mobileOpen = false"
        >
          <span class="nav-icon">{{ item.icon }}</span>
          <span class="nav-label">{{ item.label }}</span>
          <span v-if="route.name === item.name" class="nav-indicator"></span>
        </RouterLink>
      </nav>

      <!-- User -->
      <div class="sidebar-user">
        <div class="user-avatar">{{ userInitials }}</div>
        <div class="user-details">
          <span class="user-name">{{ auth.user?.firstName }} {{ auth.user?.lastName }}</span>
          <span class="user-role">{{ auth.user?.role }}</span>
        </div>
        <button class="btn btn-ghost btn-icon logout-btn" @click="handleLogout" title="Déconnexion">⏻</button>
      </div>
    </aside>

    <!-- Main -->
    <div class="main-wrap">
      <!-- Topbar -->
      <header class="topbar">
        <button class="btn btn-ghost btn-icon show-mobile" @click="mobileOpen = true">☰</button>
        <div class="topbar-title">{{ pageTitle }}</div>
        <div class="topbar-right">
          <div class="topbar-avatar">{{ userInitials }}</div>
        </div>
      </header>

      <!-- Content -->
      <main class="main-content">
        <RouterView />
      </main>
    </div>
  </div>
</template>

<style scoped>
/* ── Layout ── */
.app-layout {
  display: flex;
  height: 100vh;
  overflow: hidden;
}

/* ── Sidebar ── */
.sidebar {
  width: var(--sidebar-w);
  background: var(--sidebar-bg);
  display: flex;
  flex-direction: column;
  flex-shrink: 0;
  transition: width 0.25s ease;
  overflow: hidden;
  z-index: 100;
}
.app-layout.sidebar-collapsed .sidebar { width: var(--sidebar-collapsed-w); }

/* Logo */
.sidebar-logo {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 1.25rem 1rem;
  border-bottom: 1px solid rgba(255,255,255,0.06);
  min-height: 64px;
}
.logo-icon {
  width: 36px;
  height: 36px;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.1rem;
  font-weight: 800;
  color: white;
  flex-shrink: 0;
}
.logo-text {
  font-size: 1.1rem;
  font-weight: 700;
  color: white;
  white-space: nowrap;
  transition: opacity 0.2s;
}
.sidebar-toggle {
  margin-left: auto;
  background: none;
  border: none;
  color: var(--sidebar-text);
  cursor: pointer;
  font-size: 0.7rem;
  padding: 0.25rem;
  opacity: 0.5;
  transition: opacity 0.15s;
  flex-shrink: 0;
}
.sidebar-toggle:hover { opacity: 1; }

/* Nav */
.sidebar-nav {
  flex: 1;
  padding: 0.75rem 0.5rem;
  display: flex;
  flex-direction: column;
  gap: 0.15rem;
  overflow-y: auto;
}
.nav-item {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.65rem 0.75rem;
  border-radius: 8px;
  color: var(--sidebar-text);
  text-decoration: none;
  font-size: 0.875rem;
  font-weight: 500;
  transition: all 0.15s;
  position: relative;
  white-space: nowrap;
}
.nav-item:hover { background: var(--sidebar-hover); color: white; }
.nav-item.active { background: rgba(99,102,241,0.15); color: white; }
.nav-icon {
  font-size: 1rem;
  width: 20px;
  text-align: center;
  flex-shrink: 0;
}
.nav-label { transition: opacity 0.2s; }
.nav-indicator {
  position: absolute;
  left: 0;
  top: 50%;
  transform: translateY(-50%);
  width: 3px;
  height: 20px;
  background: var(--primary);
  border-radius: 0 3px 3px 0;
}

/* User */
.sidebar-user {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 1rem;
  border-top: 1px solid rgba(255,255,255,0.06);
  min-height: 72px;
}
.user-avatar {
  width: 36px;
  height: 36px;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 0.75rem;
  font-weight: 700;
  color: white;
  flex-shrink: 0;
}
.user-details {
  flex: 1;
  min-width: 0;
  overflow: hidden;
  transition: opacity 0.2s;
}
.user-name {
  display: block;
  font-size: 0.8rem;
  font-weight: 600;
  color: white;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.user-role {
  display: block;
  font-size: 0.7rem;
  color: var(--sidebar-text);
  text-transform: capitalize;
}
.logout-btn { color: var(--sidebar-text); font-size: 1rem; }
.logout-btn:hover { color: var(--red); background: rgba(220,38,38,0.1) !important; }

/* Collapsed state */
.app-layout.sidebar-collapsed .logo-text,
.app-layout.sidebar-collapsed .nav-label,
.app-layout.sidebar-collapsed .user-details { opacity: 0; pointer-events: none; }
.app-layout.sidebar-collapsed .sidebar-toggle { margin-left: 0; }
.app-layout.sidebar-collapsed .nav-item { justify-content: center; padding: 0.65rem; }
.app-layout.sidebar-collapsed .sidebar-user { justify-content: center; }
.app-layout.sidebar-collapsed .logout-btn { display: none; }

/* ── Main ── */
.main-wrap {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  min-width: 0;
}

/* Topbar */
.topbar {
  height: 64px;
  background: var(--surface);
  border-bottom: 1px solid var(--border);
  display: flex;
  align-items: center;
  padding: 0 1.5rem;
  gap: 1rem;
  flex-shrink: 0;
}
.topbar-title {
  font-size: 1rem;
  font-weight: 600;
  color: var(--text);
  flex: 1;
}
.topbar-right { display: flex; align-items: center; gap: 0.75rem; }
.topbar-avatar {
  width: 34px;
  height: 34px;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 0.7rem;
  font-weight: 700;
  color: white;
  cursor: pointer;
}

/* Content */
.main-content {
  flex: 1;
  overflow-y: auto;
  padding: 1.5rem;
}

/* ── Mobile ── */
.show-mobile { display: none; }
.mobile-overlay {
  display: none;
  position: fixed;
  inset: 0;
  background: rgba(0,0,0,0.5);
  z-index: 99;
}

@media (max-width: 768px) {
  .show-mobile { display: flex; }
  .sidebar {
    position: fixed;
    top: 0;
    left: 0;
    height: 100vh;
    transform: translateX(-100%);
    transition: transform 0.25s ease;
    width: var(--sidebar-w) !important;
  }
  .sidebar.mobile-open { transform: translateX(0); }
  .mobile-overlay { display: block; }
  .app-layout.sidebar-collapsed .nav-label,
  .app-layout.sidebar-collapsed .logo-text,
  .app-layout.sidebar-collapsed .user-details { opacity: 1; pointer-events: auto; }
  .main-content { padding: 1rem; }
}
</style>
