# Standard: Application & Data Security (OWASP / NCSC Baseline)
- **SEC-01 (Zero Secrets in Repo):** NEVER hardcode API keys, passwords, tokens, or SQL credentials in code, `appsettings.json`, tests, or `specs/`. Use environment variables or `.NET User Secrets`.
- **SEC-02 (Injection Prevention):** Never concatenate raw SQL, shell strings, or HTML (`innerHTML` without sanitization). Use parameterized EF Core queries and Angular template bindings.
- **SEC-03 (Input & Boundary Validation):** Validate all API DTOs, numeric ranges, and string lengths at controller/application boundaries; return RFC 7807 `ProblemDetails` without stack traces.
- **SEC-04 (Auth, CORS & Transport):** Restrict CORS to explicit origins (never `AllowAnyOrigin()` with credentials) and enforce HTTPS/secure headers on API endpoints.
- **SEC-05 (Safe Logging & Dependencies):** Never log PII, tokens, or full connection strings; verify zero high/critical CVEs (`dotnet list package --vulnerable`).
