import apiClient from './client'
import type { Agency, PagedResult } from '@/types'

export const agenciesService = {
  async getAll(page = 1, pageSize = 100, search?: string): Promise<PagedResult<Agency>> {
    const { data } = await apiClient.get<PagedResult<Agency> | Agency[] | null | undefined>('/api/agencies', {
      params: { page, pageSize, search },
    })
    if (!data) {
      return { items: [], totalCount: 0, page: 1, pageSize: 0 }
    }
    if (Array.isArray(data)) {
      return { items: data, totalCount: data.length, page: 1, pageSize: data.length }
    }
    // Si data n'a pas la bonne forme, fallback sécurisé
    if (!Array.isArray(data.items)) {
      return { items: [], totalCount: 0, page: 1, pageSize: 0 }
    }
    return data
  },

  async getById(id: string): Promise<Agency> {
    const { data } = await apiClient.get<Agency>(`/api/agencies/${id}`)
    return data
  },

  async create(agency: Partial<Agency>): Promise<Agency> {
    const { data } = await apiClient.post<Agency>('/api/agencies', agency)
    return data
  },

  async update(id: string, agency: Partial<Agency>): Promise<Agency> {
    const { data } = await apiClient.put<Agency>(`/api/agencies/${id}`, agency)
    return data
  },

  async delete(id: string): Promise<void> {
    await apiClient.delete(`/api/agencies/${id}`)
  },
}
