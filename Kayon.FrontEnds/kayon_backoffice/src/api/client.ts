/**
 * Client HTTP centralisé — équivalent IHttpClientFactory en .NET
 * - Intercepteur request : injecte le JWT automatiquement
 * - Intercepteur response : gère les 401 (refresh token) et erreurs globales
 */
import axios from 'axios'
import type { AxiosInstance } from 'axios'

function envOrDefault(value: string | undefined, fallback: string): string {
  const trimmed = value?.trim()
  return trimmed ? trimmed : fallback
}

function createClient(baseURL: string): AxiosInstance {
  const client = axios.create({
    baseURL,
    timeout: 30000,
    headers: { 'Content-Type': 'application/json' },
  })

  client.interceptors.request.use((config) => {
    const token = localStorage.getItem('access_token')
    if (token) config.headers.Authorization = `Bearer ${token}`
    return config
  })

  client.interceptors.response.use(
    (response) => response,
    async (error) => {
      if (error.response?.status === 401) {
        localStorage.removeItem('access_token')
        localStorage.removeItem('refresh_token')
        window.location.href = '/login'
      }
      return Promise.reject(error)
    },
  )

  return client
}

// Kayon.Api (principal)
const apiClient = createClient(
  envOrDefault(import.meta.env.VITE_API_BASE_URL, 'http://localhost:8080'),
)

// Kayon.Billing.Api
export const billingClient = createClient(
  envOrDefault(import.meta.env.VITE_BILLING_API_URL, 'http://localhost:8081'),
)

// Kayon.Documents.Api
export const documentsClient = createClient(
  envOrDefault(import.meta.env.VITE_DOCUMENTS_API_URL, 'http://localhost:8083/api'),
)

// Kayon.SocialService.Api
export const socialServiceClient = createClient(
  envOrDefault(import.meta.env.VITE_SOCIALSERVICE_API_URL, 'http://localhost:8084/api'),
)

export default apiClient
