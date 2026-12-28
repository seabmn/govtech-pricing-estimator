import { defineConfig, devices } from '@playwright/test';

const port = process.env['E2E_PORT'] || '4200';
const baseUrl = `http://127.0.0.1:${port}`;

export default defineConfig({
  testDir: './e2e',
  fullyParallel: false,
  forbidOnly: !!process.env['CI'],
  retries: process.env['CI'] ? 2 : 0,
  workers: 1,
  reporter: 'list',
  use: {
    video: 'retain-on-failure',
    trace: 'retain-on-failure',
    baseURL: baseUrl,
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
    timeout: 120000,
  },
});
