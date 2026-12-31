# Automated Handoff & Diagnostic Snapshot - AB-1101
- **Timestamp (UTC):** 2026-12-31T17:10:49.0411143Z
- **Queue Status:** pending
- **Reason / Gate Failure:** upstream_5xx

## Working Tree Status (git status -s)
```text
M src/Pricing.Api/Controllers/RateCardVersionsController.cs
 M src/Pricing.Application/IRateCardVersionRepository.cs
 M src/Pricing.Application/IRateCardVersionService.cs
 M src/Pricing.Application/RateCardVersionService.cs
 M src/Pricing.Infrastructure/Repositories/RateCardVersionRepository.cs
 M src/client/src/app/pricing-state.service.ts
 M src/client/src/app/rate-card/rate-card.html
 M src/client/src/app/rate-card/rate-card.ts
 M tests/Pricing.Tests/ApiIntegrationTests.cs
?? specs/reviews/AB-1101-handoff.md
?? src/Pricing.Application/UpdateRateCardRatesDto.cs
```

## Last 35 Lines of Execution Log
```text
+  this.http.post<RateCardVersionDto>(`/api/rate-card-versions/${id}/publish`, {}).subscribe({
+    next: (published) => {
+      this.loadRateCardVersions();
+      this.activeRateCardVersion.set(published);
+      this.notificationService.show('success', 'Rate card version locked and published successfully!');
+    },
+    error: (err: { error?: { message?: string; detail?: string }; status?: number; message?: string }) => {
+      const msg = err.error?.detail || err.error?.message || err.message || 'Error publishing rate card';
+      if (err?.status === 400) {
+        this.notificationService.show('error', 'Validation error: Cannot publish rate card with missing or invalid role rates.');
+      } else if (err?.status === 403) {
+        this.notificationService.show('error', 'Unauthorized');
+      } else {
+        this.notificationService.show('error', msg);
+      }
+    }
+  });
+}
+
 showError(message: string) {
   this.notificationService.show('error', message);
 }
 

[0m
[0mâ† [0mWrite src/client/src/app/rate-card/rate-card.ts
Wrote file successfully.
[0m
[0mâ† [0mWrite src/client/src/app/rate-card/rate-card.html
Wrote file successfully.
[0m
[0mâ† [0mWrite src/client/src/app/rate-card/rate-card.ts
Wrote file successfully.
[0m
[91m[1mError: [0mThis model is currently experiencing high demand. Spikes in demand are usually temporary. Please try again later.
```