import { defineConfig, devices } from '@playwright/test';
import path from 'node:path';
import os from 'node:os';

const testRoot = path.join(os.tmpdir(), `sospy-dashboard-playwright-${process.pid}`);

export default defineConfig({
  testDir: './tests',
  testMatch: 'dashboard_auth.spec.ts',
  timeout: 60_000,
  expect: { timeout: 15_000 },
  fullyParallel: false,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 1 : 0,
  workers: 1,
  reporter: 'list',
  use: {
    baseURL: 'http://localhost:3000',
    trace: 'retain-on-failure',
    screenshot: 'only-on-failure',
    ...devices['Desktop Chrome'],
  },
  webServer: [
    {
      name: 'S.O.S-PY backend',
      command: 'node --require ./tests/server_firebase_verifier_preload.js server.js',
      url: 'http://127.0.0.1:3001/health/live',
      reuseExistingServer: !process.env.CI,
      stdout: 'pipe',
      stderr: 'pipe',
      timeout: 60_000,
      env: {
        NODE_ENV: 'test',
        PORT: '3001',
        SOSPY_JWT_SECRET: 'playwright-only-secret-0123456789-abcdef',
        SOSPY_ADMIN_USERNAME: 'sospy_playwright_admin',
        SOSPY_ADMIN_PASSWORD: 'Playwright-Only-Password-2026!',
        SOSPY_DATABASE_PATH: path.join(testRoot, 'dashboard.sqlite'),
        SOSPY_MIGRATION_BACKUP_DIR: path.join(testRoot, 'migration'),
        SOSPY_BACKUP_DIR: path.join(testRoot, 'backups'),
        SOSPY_EVIDENCE_BACKUP_DIR: path.join(testRoot, 'evidence-backups'),
        SOSPY_BACKUP_INTERVAL_HOURS: '0',
        SOSPY_ALLOWED_ORIGINS: 'http://127.0.0.1:3000,http://localhost:3000',
      },
    },
    {
      name: 'React Dashboard',
      command: 'npm start',
      url: 'http://localhost:3000',
      reuseExistingServer: !process.env.CI,
      stdout: 'pipe',
      stderr: 'pipe',
      timeout: 120_000,
      env: { BROWSER: 'none', CI: 'true', PORT: '3000' },
    },
  ],
});
