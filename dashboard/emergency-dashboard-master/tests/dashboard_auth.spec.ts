import { expect, test } from '@playwright/test';
import { io } from 'socket.io-client';

test('operador inicia y cierra sesión contra el servidor HTTP real', async ({ page }) => {
  await page.goto('/');
  await expect(page.getByRole('heading', { name: /bienvenido, operador/i })).toBeVisible();

  await page.getByPlaceholder('ID de operador').fill('sospy_playwright_admin');
  await page.getByPlaceholder('••••••••').fill('Playwright-Only-Password-2026!');
  await page.getByRole('button', { name: /acceder al comando/i }).click();

  await expect(page.getByRole('heading', { name: 'Command Center' })).toBeVisible();
  await expect(page.getByTitle('Cerrar sesión')).toBeVisible();

  await page.getByTitle('Cerrar sesión').click();
  await expect(page.getByRole('heading', { name: /bienvenido, operador/i })).toBeVisible();
});


test('Dashboard recibe un SOS ciudadano, muestra su marcador y actualiza estado atendiendo', async ({ page }) => {
  const emergencyId = 'EMG_DASHBOARD_BROWSER_001';
  const sockets: Array<ReturnType<typeof io>> = [];
  try {
    await page.goto('/');
    await page.getByPlaceholder('ID de operador').fill('sospy_playwright_admin');
    await page.getByPlaceholder('••••••••').fill('Playwright-Only-Password-2026!');
    await page.getByRole('button', { name: /acceder al comando/i }).click();
    await expect(page.getByRole('heading', { name: 'Command Center' })).toBeVisible();

    const token = await page.evaluate(() => localStorage.getItem('sospyToken'));
    expect(token).toBeTruthy();
    const dashboard = io('http://127.0.0.1:3001/dashboard', { auth: { token }, transports: ['websocket'], reconnection: false });
    sockets.push(dashboard);
    await new Promise<void>((resolve, reject) => {
      const timer = setTimeout(() => reject(new Error('Dashboard socket timeout')), 12000);
      dashboard.once('connect', () => { clearTimeout(timer); resolve(); });
      dashboard.once('connect_error', error => { clearTimeout(timer); reject(error); });
    });

    const citizen = io('http://127.0.0.1:3001/mobile', {
      auth: { firebaseIdToken: 'sospy-test-citizen-token-2026-0001' },
      transports: ['websocket'],
      reconnection: false,
    });
    sockets.push(citizen);
    await new Promise<void>((resolve, reject) => {
      const timer = setTimeout(() => reject(new Error('Citizen socket timeout')), 12000);
      citizen.once('connect', () => { clearTimeout(timer); resolve(); });
      citizen.once('connect_error', error => { clearTimeout(timer); reject(error); });
    });

    const ack = new Promise<any>((resolve, reject) => {
      const timer = setTimeout(() => reject(new Error('Citizen SOS acknowledgement timeout')), 15000);
      citizen.on('message', message => {
        if (message?.type === 'emergency_received_ack' && message.emergencyId === emergencyId) {
          clearTimeout(timer);
          resolve(message);
        }
      });
    });
    citizen.emit('message', {
      type: 'emergency_activated',
      messageId: 'dashboard-browser-sos-0001',
      emergencyId,
      ownerUid: 'sospy-test-citizen-uid-001',
      triggerType: 'manual',
      originalTimestamp: new Date().toISOString(),
      userProfile: { name: 'Ciudadano Playwright', fullName: 'Ciudadano Playwright' },
      medicalProfile: {},
      contacts: [],
      location: { latitude: -25.2637, longitude: -57.5759, accuracy: 15, quality: 'high', source: 'test', address: { city: 'Asunción' } },
    });

    const acknowledgement = await ack;
    expect(acknowledgement.duplicate).toBe(false);
    await expect(page.getByText('Ciudadano Playwright').first()).toBeVisible();
    await expect(page.locator('.leaflet-marker-icon.custom-emergency-marker')).toHaveCount(1);

    const attended = new Promise<void>((resolve, reject) => {
      const timer = setTimeout(() => reject(new Error('Dashboard attended event timeout')), 15000);
      dashboard.on('message', message => {
        if (message?.type === 'emergency_attended' && message.emergency?.id === emergencyId) {
          clearTimeout(timer);
          resolve();
        }
      });
    });
    dashboard.emit('message', {
      type: 'emergency_attend',
      emergencyId,
      operator: '@sospy_playwright_admin',
      notes: 'Validación Playwright aislada',
    });
    await attended;
    await expect(page.getByText('ATTENDING').first()).toBeVisible();
  } finally {
    sockets.forEach(socket => socket.close());
  }
});
