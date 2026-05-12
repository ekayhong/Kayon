import { billingClient } from './client'
import type { Donation } from '@/types'

export const donationsService = {
  async getAll(): Promise<Donation[]> {
    const { data } = await billingClient.get<Donation[]>('/donation/donations')
    return data
  },

  async getById(id: string): Promise<Donation> {
    const { data } = await billingClient.get<Donation>(`/donation/donations/${id}`)
    return data
  },
}
