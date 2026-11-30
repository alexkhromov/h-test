import { test, expect } from '@playwright/test';
import { LoginPage } from '../pages/LoginPage';
import { requireEnv } from '../../fixtures/env';

test.describe('Логин в бэк-офис', () => {
  test.skip(!process.env.WEB_BASE_URL, 'WEB_BASE_URL не задан');

  test('успешный вход с валидными учётными данными', async ({ page }) => {
    const loginPage = new LoginPage(page);
    await loginPage.open();
    await expect(loginPage.username).toBeVisible();

    await loginPage.login(requireEnv('WEB_USER'), requireEnv('WEB_PASSWORD'));

    // После входа Keycloak возвращает на хост бэк-офиса и отображается главное меню
    const boHost = new URL(requireEnv('WEB_BASE_URL')).host;
    await expect(page).toHaveURL((url) => url.host === boHost);
    await expect(page.locator('header').getByRole('link', { name: 'Задачи' })).toBeVisible();
  });

  test('вход с неверным паролем отклоняется', async ({ page }) => {
    const loginPage = new LoginPage(page);
    await loginPage.open();

    await loginPage.login(requireEnv('WEB_USER'), `wrong-${Date.now()}`);

    await expect(loginPage.error.first()).toBeVisible();
    await expect(loginPage.username).toBeVisible();
  });
});
