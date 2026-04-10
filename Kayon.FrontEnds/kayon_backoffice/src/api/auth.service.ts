import apiClient from './client'
import type { LoginRequest } from '@/types'

// Réponse de /api/auth/backoffice-login
interface BackOfficeLoginResponse {
  success: boolean
  message: string
  data: {
    accessToken: string
    refreshToken: string
    expiresAt: string
    user: {
      id: string
      email: string
      firstName: string
      lastName: string
      role: string
    }
  }
}

export const authService = {
  async login(payload: LoginRequest): Promise<{ token: string; refreshToken: string }> {
    const backofficeKey = import.meta.env.VITE_BACKOFFICE_API_KEY as string
    const { data } = await apiClient.post<BackOfficeLoginResponse>(
      '/api/auth/backoffice-login',
      { email: payload.email, password: payload.password },
      { headers: { 'X-BackOffice-Key': backofficeKey } },
    )
    return {
      token: data.data.accessToken,
      refreshToken: data.data.refreshToken,
    }
  },

  async logout(): Promise<void> {
    await apiClient.post('/api/auth/logout').catch(() => {})
  },
}
