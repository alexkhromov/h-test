/** Обязательная переменная окружения: падаем с понятной ошибкой, значение не логируем. */
export function requireEnv(name: string): string {
  const value = process.env[name];
  if (!value) {
    throw new Error(`Переменная окружения ${name} не задана. Заполните config/.env и выполните scripts/load-env.ps1`);
  }
  return value;
}
