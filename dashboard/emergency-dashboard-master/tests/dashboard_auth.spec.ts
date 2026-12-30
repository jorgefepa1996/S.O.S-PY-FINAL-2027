import { expect, test } from '@playwright/test';

test('operador inicia y cierra sesión contra el servidor HTTP real', async ({ page }) => {
  await page.goto('/');
  await expect(page.getByRole('heading', { name: /bienvenido, operador/i })).toBeVisible();

  await page.getByPlaceholder('ID de operador').fill('sospy_playwright_admin');
  await page.getByPlaceholder('••••••••').fill('Playwright-Only-Password-2026!');
  await page.getByRole('button', { name: /acceder al comando/i }).click();

  await expect(page.getByRole('heading', { name: 'Command Center' })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Cerrar sesión' })).toBeVisible();

  await page.getByRole('button', { name: 'Cerrar sesión' }).click();
  await expect(page.getByRole('heading', { name: /bienvenido, operador/i })).toBeVisible();
});
