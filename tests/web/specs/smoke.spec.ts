import { test, expect } from '@playwright/test';

// Пример-заглушка. Удалить/заменить, когда появится реальный стенд.
test.describe('Smoke', () => {
  test.skip(!process.env.WEB_BASE_URL, 'WEB_BASE_URL не задан');

  test('главная страница открывается', async ({ page }) => {
    const response = await page.goto('/');
    expect(response?.ok()).toBeTruthy();
  });
});
