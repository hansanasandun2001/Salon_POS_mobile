# Changelog

## 1.0.0 (2026-12-02)

First release of Salora POS Mobile (Android, salon module).

- Login, forgot password, biometric lock (only with a valid saved login).
- Salon POS: dashboard, checkout (works offline, syncs later), customers, services, products, settings.
- Release builds use the live backend URL by default.
- Release signing via `android/key.properties` (falls back to the debug key when missing).
