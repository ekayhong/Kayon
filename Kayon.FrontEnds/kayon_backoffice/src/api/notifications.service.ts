import apiClient from './client'
import type {
  UserNotification,
  CreateNotificationRequest,
  CreateTargetedNotificationRequest,
  NotificationDispatchResult,
  PagedResult,
} from '@/types'

export const notificationsService = {
  async getAll(page = 1, pageSize = 20): Promise<PagedResult<UserNotification>> {
    const { data } = await apiClient.get<PagedResult<UserNotification>>('/api/notifications', {
      params: { page, pageSize },
    })
    return data
  },

  async create(request: CreateNotificationRequest): Promise<UserNotification> {
    const { data } = await apiClient.post<UserNotification>('/api/notifications', request)
    return data
  },

  async dispatch(request: CreateTargetedNotificationRequest): Promise<NotificationDispatchResult> {
    const { data } = await apiClient.post<NotificationDispatchResult>('/api/notifications/dispatch', request)
    return data
  },

  async markAsRead(id: string): Promise<void> {
    await apiClient.post(`/api/notifications/${id}/read`)
  },

  async markAllAsRead(): Promise<void> {
    await apiClient.post('/api/notifications/read-all')
  },
}
