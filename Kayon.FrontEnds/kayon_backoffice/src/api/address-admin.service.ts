import apiClient from './client'
import type { AddressLookupConfig, AddressLookupMetrics } from '@/types'

export const addressAdminService = {
  async getMetrics(): Promise<AddressLookupMetrics> {
    const { data } = await apiClient.get<AddressLookupMetrics>('/api/address/metrics')
    return data
  },

  async getConfig(): Promise<AddressLookupConfig> {
    const { data } = await apiClient.get<AddressLookupConfig>('/api/address/config')
    return data
  },

  async updateConfig(config: AddressLookupConfig): Promise<AddressLookupConfig> {
    const { data } = await apiClient.put<AddressLookupConfig>('/api/address/config', {
      fallbackEnabled: config.fallbackEnabled,
    })
    return data
  },
}
