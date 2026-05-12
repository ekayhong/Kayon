/**
 * Store Auth — équivalent d'un singleton AuthService en .NET
 * Pinia = Vuex moderne, similaire à un service injecté avec état
 */
import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { jwtDecode } from 'jwt-decode'
import { authService } from '@/api/auth.service'
import type { AuthUser, LoginRequest } from '@/types'

interface JwtPayload {
  nameid: string
  email: string
  unique_name: string
  role: string
  FirstName: string
  LastName: string
  exp: number
}

export const useAuthStore = defineStore('auth', () => {
  // ── State ────────────────────────────────────────────────────
  const token = ref<string | null>(localStorage.getItem('access_token'))
  const user = ref<AuthUser | null>(null)

  // ── Getters (computed) ───────────────────────────────────────
  const isAuthenticated = computed(() => !!token.value && !isTokenExpired())
  const isSuperAdmin = computed(() => user.value?.role === 'superadmin')

  // ── Actions ──────────────────────────────────────────────────
  function isTokenExpired(): boolean {
    if (!token.value) return true
    try {
      const { exp } = jwtDecode<JwtPayload>(token.value)
      return Date.now() >= exp * 1000
    } catch {
      return true
    }
  }

  function loadUserFromToken(): void {
    if (!token.value) return
    try {
      const payload = jwtDecode<JwtPayload>(token.value)
      user.value = {
        id: payload.nameid,
        email: payload.email,
        firstName: payload.FirstName,
        lastName: payload.LastName,
        role: payload.role,
      }
    } catch {
      user.value = null
    }
  }

  async function login(credentials: LoginRequest): Promise<void> {
    const response = await authService.login(credentials)
    token.value = response.token
    localStorage.setItem('access_token', response.token)
    if (response.refreshToken) {
      localStorage.setItem('refresh_token', response.refreshToken)
    }
    loadUserFromToken()
  }

  async function logout(): Promise<void> {
    await authService.logout()
    token.value = null
    user.value = null
    localStorage.removeItem('access_token')
    localStorage.removeItem('refresh_token')
  }

  // Initialisation au démarrage
  if (token.value && !isTokenExpired()) {
    loadUserFromToken()
  } else if (token.value) {
    localStorage.removeItem('access_token')
    token.value = null
  }

  return { token, user, isAuthenticated, isSuperAdmin, login, logout }
})
