import { Page } from '@playwright/test';

/** Базовый Page Object. Конкретные страницы наследуются от него. */
export abstract class BasePage {
  constructor(protected readonly page: Page) {}

  abstract readonly path: string;

  async open(): Promise<void> {
    await this.page.goto(this.path);
  }
}
