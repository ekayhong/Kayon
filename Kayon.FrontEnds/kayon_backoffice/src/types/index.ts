// ── Auth ──────────────────────────────────────────────────────
export interface LoginRequest {
  email: string
  password: string
}

export interface LoginResponse {
  token: string
  refreshToken: string
  expiresAt: string
}

export interface AuthUser {
  id: string
  email: string
  firstName: string
  lastName: string
  role: string
}

// ── Pagination ────────────────────────────────────────────────
export interface PagedResult<T> {
  items: T[]
  totalCount: number
  page: number
  pageSize: number
}

// ── Agency ────────────────────────────────────────────────────
export interface Agency {
  id: string
  code?: string
  legalName: string
  email?: string
  phone?: string
  siret?: string
  establishmentId?: string
  brandColor?: string
  isActive: boolean
  createdAt: string
}

// ── User ──────────────────────────────────────────────────────
export interface User {
  id: string
  email: string
  firstName: string
  lastName: string
  role: string
  isActive: boolean
  createdAt: string
}

// ── Donation ──────────────────────────────────────────────────
export interface Donation {
  id: string
  amountMinor: number
  currency: string
  interval: 'OneTime' | 'Monthly'
  status: 'Pending' | 'Completed' | 'Failed' | 'Cancelled'
  userId?: string
  customerEmail?: string
  createdAt: string
}

// ── Document Template ─────────────────────────────────────────
export interface DocumentTemplate {
  id: string
  name: string
  description?: string
  type: string
  category: string
  propertyType?: string
  transactionType?: string
  isGlobal: boolean
  isActive: boolean
  agencyId?: string
  htmlUrl?: string
  fileSize?: number
  createdAt: string
  updatedAt?: string
}

// ── Notification ──────────────────────────────────────────────
export interface UserNotification {
  id: string
  userId: string
  type: string
  title: string
  message: string
  isRead: boolean
  actionUrl?: string
  createdAt: string
}

export interface CreateNotificationRequest {
  title: string
  message: string
  type?: string
  actionUrl?: string
}

export interface CreateTargetedNotificationRequest {
  title: string
  message: string
  type?: string
  actionUrl?: string
  sendToAll: boolean
  userIds?: string[]
}

export interface NotificationDispatchResult {
  createdCount: number
  skippedCount: number
  skippedUserIds: string[]
}

// ── Dashboard Stats ───────────────────────────────────────────
export interface DashboardStats {
  totalAgencies: number
  activeAgencies: number
  totalUsers: number
  activeUsers: number
}

// ── Address Lookup Admin ─────────────────────────────────────
export interface AddressProviderMetrics {
  provider: string
  attempts: number
  successes: number
  failures: number
  averageLatencyMs: number
}

export interface AddressLookupMetrics {
  requests: number
  cacheHits: number
  cacheMisses: number
  cacheHitRate: number
  providers: AddressProviderMetrics[]
}

export interface AddressLookupConfig {
  fallbackEnabled: boolean
}

// ── API Error ─────────────────────────────────────────────────
export interface ApiError {
  message: string
  statusCode: number
}
