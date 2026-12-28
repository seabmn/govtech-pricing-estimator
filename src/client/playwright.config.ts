import { defineConfig, devices } from '@playwright/test';

const port = process.env['E2E_PORT'] || '4200';
const baseUrl = `http://127.0.0.1:${port}`;

export default defineConfig({
  testDir: './e2e',
  timeout: 20000,
  expect: { timeout: 5000 },
  fullyParallel: false,
  forbidOnly: !!process.env['CI'],
  retries: 0,
  workers: 1,
  reporter: 'list',
  use: {
    video: 'retain-on-failure',
    trace: 'retain-on-failure',
    baseURL: baseUrl,
    actionTimeout: 5000,
    navigationTimeout: 10000,
  },
  projects: [
    { name: 'feature-walkthrough', testMatch: /ab-\d+-.+\.spec\.ts/, use: { video: 'on' } },
    {
      name: 'chromium',
      use: {
        video: 'retain-on-failure',
        trace: 'retain-on-failure',
        ...devices['Desktop Chrome'],
      },
    },
  ],
  webServer: {
    command: `npx ng serve --host 127.0.0.1 --port ${port}`,
    url: baseUrl,
    reuseExistingServer: !process.env['CI'] && !process.env['E2E_PORT'],
    timeout: 60000,
  },
});
