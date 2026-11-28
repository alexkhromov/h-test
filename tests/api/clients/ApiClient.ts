import { APIRequestContext, APIResponse } from '@playwright/test';

/** Базовый API-клиент поверх Playwright request. Сюда же — авторизация, общие заголовки. */
export class ApiClient {
  constructor(protected readonly request: APIRequestContext) {}

  get(url: string, params?: Record<string, string | number | boolean>): Promise<APIResponse> {
    return this.request.get(url, { params });
  }

  post(url: string, data?: unknown): Promise<APIResponse> {
    return this.request.post(url, { data });
  }
}
