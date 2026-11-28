import { test, expect } from '@playwright/test';
import { ApiClient } from '../clients/ApiClient';

// Пример-заглушка. Путь эндпоинта заменить на реальный.
test.describe('API health', () => {
  test.skip(!process.env.API_BASE_URL, 'API_BASE_URL не задан');

  test('сервис отвечает', async ({ request }) => {
    const api = new ApiClient(request);
    const res = await api.get('/health');
    expect(res.status()).toBeLessThan(500);
  });
});
