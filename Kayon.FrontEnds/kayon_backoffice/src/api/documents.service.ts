import { documentsClient } from './client'
import type { DocumentTemplate } from '@/types'

interface ApiResponse<T> {
  success: boolean
  message: string
  data: T
}

export const documentsService = {
  async getTemplates(agencyId?: string, globalOnly?: boolean): Promise<DocumentTemplate[]> {
    const params: Record<string, string> = {}
    if (agencyId) params.agencyId = agencyId
    if (globalOnly !== undefined) params.globalOnly = String(globalOnly)
    const { data } = await documentsClient.get<ApiResponse<DocumentTemplate[]>>('/api/documents/templates', { params })
    return data.data ?? []
  },

  async deleteTemplate(id: string): Promise<void> {
    await documentsClient.delete(`/api/documents/templates/${id}`)
  },

  async updateTemplate(
    id: string,
    payload: {
      name: string
      description?: string
      type: string
      category: string
      propertyType?: string
      transactionType?: string
    },
  ): Promise<void> {
    await documentsClient.put(`/api/documents/templates/${id}`, payload)
  },

  async updateTemplateHtml(id: string, htmlFile: File): Promise<void> {
    const fd = new FormData()
    fd.append('htmlFile', htmlFile)
    await documentsClient.put(`/api/documents/templates/${id}/html`, fd, {
      headers: { 'Content-Type': 'multipart/form-data' },
    })
  },

  async uploadTemplate(formData: FormData): Promise<void> {
    await documentsClient.post('/api/documents/templates/upload', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    })
  },

  async makeGlobal(id: string, agencyId: string): Promise<void> {
    await documentsClient.patch(`/api/documents/templates/${id}/make-global`, null, {
      params: { agencyId },
    })
  },
}
