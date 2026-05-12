import apiClient from './client'
import type { User, PagedResult } from '@/types'

export const usersService = {
  async getAll(page = 1, pageSize = 100): Promise<PagedResult<User>> {
    const { data } = await apiClient.get<PagedResult<User>>('/api/users', {
      params: { page, pageSize },
    })
    return data
  },

  async getByAgency(agencyId: string, page = 1, pageSize = 100): Promise<PagedResult<User>> {
    const { data } = await apiClient.get<PagedResult<User>>(`/api/agencies/${agencyId}/users`, {
      params: { page, pageSize },
    })
    return data
  },

  async getById(id: string): Promise<User> {
    const { data } = await apiClient.get<User>(`/api/users/${id}`)
    return data
  },

  async toggleActive(id: string, isActive: boolean): Promise<void> {
    await apiClient.put(`/api/users/${id}`, { isActive })
  },
}
