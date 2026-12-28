# Privacy policy — Pocket ID for TerraMaster TOS 7

Last updated: 2026-12-28. This policy covers the TOS 7 package of Pocket ID published by Venel (https://github.com/v3nel/tos-pocket-id). The package runs the upstream application (https://github.com/pocket-id/pocket-id) on your own NAS.

## 1. Who is responsible (Data Controller)

The package is self-hosted. You, the owner of the NAS, are the only controller of the data the application stores. The package author (Venel) does not run any server for this app and receives no data from your installation: no telemetry, no analytics, and no crash reports are added by the package.

## 2. What is stored, and where (Data Flow)

- SQLite database, passkey credentials, OIDC client configurations, and encryption key under /Volume1/DockerAppData/pocket-id/data.

## 3. Retention period

Identity records and OIDC configuration remain on your NAS until you remove them in the UI or delete the data folder. Uninstalling the app keeps the application data folder unless you choose "Delete application data" in the App Center; when you do, it is permanently removed.

## 4. Your rights & self-service procedure (Access, Rectification, Export, Deletion)

Because all data stays on your own NAS (or browser for client-side apps), you can exercise every data subject right directly without contacting a third party (GDPR Articles 15–21 where applicable):

- **Access**: Open the application web UI or browse `/Volume1/DockerAppData/pocket-id` via the TOS File Manager to inspect all stored files and records.
- **Rectification (Correction)**: Edit or update records directly inside the application UI, or edit configuration files under `/Volume1/DockerAppData/pocket-id`.
- **Portability (Export)**: Export data from the application UI (where supported) or copy `/Volume1/DockerAppData/pocket-id` via the TOS File Manager or NAS backup tools.
- **Erasure (Deletion)**: Delete individual items inside the application UI, or erase all application data via App Center → Pocket ID → Uninstall → "Delete application data" (or delete `/Volume1/DockerAppData/pocket-id` in File Manager).

If other users access your NAS instance, you (the NAS administrator) are responsible for responding to their rights requests.

## 5. Security measures

- Container hardening: runs as non-root UID:GID `65532:65532`, `cap_drop: [ALL]`, `security_opt: [no-new-privileges:true]`, `init: true`, `stop_grace_period: 30s`, no `--privileged`, no `network_mode: host`, and Docker Hub image pinned by SHA-256 digest.
- No hardcoded credentials in `docker-compose.yml`.
- Keep the NAS and this app updated, use strong passwords, and do not expose the port to the Internet without a reverse proxy with HTTPS.

## 6. Third-party APIs & data sharing

The TOS 7 package itself shares no data with any third party. Outbound network connections and third-party APIs used by the application:

- Analytics, version checks, and external icon libraries are explicitly disabled (ANALYTICS_DISABLED=true, VERSION_CHECK_DISABLED=true, ICON_LIBRARY_URL=disabled).
- Outbound connections only occur if you configure an optional SMTP server or LDAP directory.
- No data is sent to the TOS package author.

## 7. Deletion channel and contact

- **Deletion channel**: App Center → Pocket ID → Uninstall → choose to delete the application data, or delete `/Volume1/DockerAppData/pocket-id` in the TOS File Manager.
- **Package or policy questions**: Open an issue at https://github.com/v3nel/tos-pocket-id/issues (do not post personal data).
- **Upstream application support**: https://github.com/pocket-id/pocket-id/issues
