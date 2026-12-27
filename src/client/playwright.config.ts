import { defineConfig, devices } from '@playwright/test';

export default defineConfig({
  testDir: './e2e',
  fullyParallel: true,
  forbidOnly: !!process.env['CI'],
  retries: process.env['CI'] ? 2 : 0,
  workers: process.env['CI'] ? 1 : undefined,
  reporter: 'html',
  use: {
    video: 'retain-on-failure',
    trace: 'retain-on-failure',
    baseURL: 'http://localhost:4200',
    trace: 'on-first-retry',
  },
  projects: [
    { name: 'feature-walkthrough', testMatch: /ab-\d+-.+\.spec\.ts/, use: { video: 'on' } },
    {
      name: 'chromium',
      use: {
    video: 'retain-on-failure',
    trace: 'retain-on-failure', ...devices['Desktop Chrome'] },
    },
  ],
  webServer: {
    command: 'npm start',
    url: 'http://localhost:4200',
    reuseExistingServer: !process.env['CI'],
    timeout: 120000,
  },
});

