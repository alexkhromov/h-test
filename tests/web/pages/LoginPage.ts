import { Locator, Page } from '@playwright/test';
import { BasePage } from './BasePage';

/**
 * Страница входа в бэк-офис (Keycloak, realm Backoffice).
 * При открытии корня бэк-офиса неавторизованного пользователя редиректит на Keycloak.
 */
export class LoginPage extends BasePage {
  readonly path = '/';

  readonly title: Locator;
  readonly username: Locator;
  readonly password: Locator;
  readonly submit: Locator;
  readonly error: Locator;

  constructor(page: Page) {
    super(page);
    this.title = page.locator('#kc-page-title');
    this.username = page.locator('#username');
    this.password = page.locator('#password');
    this.submit = page.locator('#kc-login');
    this.error = page.locator('#input-error, .pf-c-alert, .alert-error');
  }

  async login(user: string, password: string): Promise<void> {
    await this.username.fill(user);
    await this.password.fill(password);
    await this.submit.click();
  }
}
