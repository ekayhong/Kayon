import apiClient from './client'
import type { Agency, PagedResult } from '@/types'

export const agenciesService = {
  async getAll(page = 1, pageSize = 100): Promise<PagedResult<Agency>> {
    const { data } = await apiClient.get<PagedResult<Agency> | Agency[]>('/api/agencies', {
      params: { page, pageSize },
    })
    // Le backend retourne Agency[] directement quand page=1&pageSize=20 sans search
    if (Array.isArray(data)) {
      return { items: data, totalCount: data.length, page: 1, pageSize: data.length }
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
