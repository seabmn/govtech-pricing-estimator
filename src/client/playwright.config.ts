import { defineConfig, devices } from '@playwright/test';

const apiPort = process.env['API_PORT'] || '5194';
const e2ePort = process.env['E2E_PORT'] || '4200';
const baseURL = `http://127.0.0.1:${e2ePort}`;

export default defineConfig({
  timeout: 120000,
  testDir: './e2e',
  fullyParallel: false,
  workers: 1,
  reporter: 'list',
  use: {
    baseURL,
    trace: 'retain-on-failure',
    video: 'on'
  },
  projects: [
    {
      name: 'feature-walkthrough',
      use: {
        ...devices['Desktop Chrome'],
        viewport: { width: 1280, height: 800 },
        video: 'on'
      }
    }
  ],
  webServer: [
    {
      command: `dotnet run --no-launch-profile --project ../Pricing.Api/Pricing.Api.csproj --urls http://127.0.0.1:${apiPort}`,
      url: `http://127.0.0.1:${apiPort}/api/roles`,
      reuseExistingServer: true,
      timeout: 120000
    },
    {
      command: `npx ng serve --host 127.0.0.1 --port ${e2ePort}`,
      url: baseURL,
      reuseExistingServer: true,
      timeout: 120000
    }
  ]
});
