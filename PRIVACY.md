# Privacy policy — Pocket ID for TOS 7

This policy covers the TerraMaster TOS 7 package of Pocket ID published by Venel from https://github.com/v3nel/tos-pocket-id. It describes the package as shipped (Pocket ID 2.19.3, package version 2.19.4). The NAS administrator operates the application. Venel does not run it and does not receive its data.

## Who is responsible

The person who installs this package on their TOS NAS is the operator of that Pocket ID instance. End users (people who sign in with a passkey) have a relationship with that operator, not with Venel. Questions about a particular installation go to the operator. Questions about this package go to https://github.com/v3nel/tos-pocket-id/issues.

## What is stored, and where

Everything the application writes stays on the NAS, under the data directory TOS maps from the Compose bind mount `./data` (on the device, `/Volume<N>/DockerAppData/pocket-id/data`). A second mount, `./cache`, holds only temporary files (`TMPDIR`).

Pocket ID 2.19.3 stores, in the SQLite database `data/pocket-id.db` and in `data/uploads`:

- user accounts (name, username, email address, groups, and profile fields the administrator enters)
- passkey public credentials (credential identifiers and public keys; Pocket ID never stores a password)
- OIDC and OAuth clients, client secrets, and related settings
- sessions and the audit log
- files the administrator or users upload, such as logos and profile pictures

The package also creates `data/encryption_key` on first start if the file is missing. That key encrypts secrets kept in the database (signing keys and stored passwords such as an SMTP or LDAP password the administrator later configures). It is 32 random bytes, mode 600, owned by UID 65532. It is not embedded in the package.

Docker keeps the container's own stdout logs (driver `json-file`, 10 MB, 3 files for Pocket ID). Those logs live in Docker Engine storage and are removed when the container is removed. They can contain IP addresses and usernames if the log level is left at `info`. The package does not set `LOG_QUERY_ARGS`, so SQL parameter values are not written to the logs.

No file is written outside those two bind mounts and Docker's own container storage.

## How long it is kept

- Accounts, passkeys, clients, uploads, and the encryption key remain until an administrator deletes them in the Pocket ID UI, or until the application is uninstalled with data deletion checked.
- The audit log is deleted after 90 days (`AUDIT_LOG_RETENTION_DAYS` default in Pocket ID 2.19.3).
- Files under `./cache` can be deleted at any time. Pocket ID recreates what it still needs.
- Uninstall without the "delete data" option keeps `/Volume<N>/DockerAppData/pocket-id/`. Uninstall with that option removes those directories (TOS guide, chapter 9.6.4). Reinstalling while keeping data reuses the same encryption key and database.

## Sharing with third parties

Venel receives nothing from an installed package. There is no telemetry added by the packaging.

With the defaults in this package, Pocket ID does not call out:

- analytics are off (`ANALYTICS_DISABLED=true`), so the anonymous daily heartbeat (version and a random instance id) is not sent
- the update check is off (`VERSION_CHECK_DISABLED=true`), so GitHub is not asked whether a new version exists
- the icon library is off (`ICON_LIBRARY_URL=disabled`), so `cdn.jsdelivr.net` is not contacted
- no MaxMind license key is set, so the GeoLite city database is not downloaded and sign-ins are not geolocated

The administrator can turn those back on, or can configure features that contact other servers. Those connections exist only because the administrator configured them:

- SMTP, if email is enabled
- LDAP, if directory sync is enabled
- OIDC clients, including logo URLs, metadata documents, back-channel logout, and federated keys
- SCIM, if enabled
- an audit-log collector, if `AUDIT_LOG_STREAM_URL` is set
- GeoIP, if the administrator adds `MAXMIND_LICENSE_KEY` (download from MaxMind)

Pocket ID 2.19.3 does not define `FIDO_MDS_URL` or `FIDO_CMDS_URL`. This package does not set them.

## Security

The process runs as UID/GID 65532, with every capability dropped and `no-new-privileges` set. The encryption key is created on the data volume and is not reused from the image. Passkeys require HTTPS in the browser. The container itself listens with HTTP on port 1411. Put an HTTPS reverse proxy in front of it and set `APP_URL` to that public origin before creating a passkey. `TRUST_PROXY` trusts private networks so the proxy can pass the client address.

`HOME` is not set. The distroless image does not read `HOME` and does not use `/.ollama`.

## Access, correction, deletion

The NAS administrator uses the Pocket ID web interface on port 1411:

- view and edit users, passkeys, clients, and the audit log
- delete a user, a passkey, or a client from that interface
- delete all application data by uninstalling Pocket ID in App Center and checking deletion of data

A person who has an account asks the NAS administrator to export, correct, or delete it. Venel cannot do that for an installation it does not operate.

## Contact

https://github.com/v3nel/tos-pocket-id/issues

Upstream project and documentation: https://pocket-id.org and https://github.com/pocket-id/pocket-id/issues. Pocket ID is Copyright (c) 2024, Elias Schneider, BSD-2-Clause. This packaging is Copyright (c) 2026 Venel, MIT License.

---

## Résumé en français

Cette politique concerne le paquet TOS 7 de Pocket ID publié par Venel. L'administrateur du NAS est l'opérateur de l'instance. Venel ne la fait pas tourner et ne reçoit aucune donnée.

Pocket ID enregistre sur le NAS, dans le montage `./data` (donc sous `/Volume<N>/DockerAppData/pocket-id/data`) : les comptes, les passkeys (clés publiques, pas de mot de passe), les clients OIDC, les sessions, le journal d'audit, les fichiers déposés, et le fichier `data/encryption_key` créé au premier démarrage s'il manque. Le montage `./cache` ne contient que des fichiers temporaires. Rien n'est écrit en dehors de ces montages et du stockage Docker du conteneur.

Les comptes et la clé restent jusqu'à suppression dans l'interface ou désinstallation avec suppression des données. Le journal d'audit est purgé au bout de 90 jours. Sans la case de suppression, TOS conserve `DockerAppData`. Avec la case, ces répertoires sont effacés (guide, chapitre 9.6.4).

Par défaut, le paquet coupe l'analytique, la vérification de version, la bibliothèque d'icônes et ne fournit pas de clé MaxMind : aucune géolocalisation, aucun envoi vers l'amont. Les seules connexions externes sont celles que l'administrateur active ensuite (SMTP, LDAP, clients OIDC, SCIM, export du journal, GeoIP).

L'administrateur consulte, corrige et supprime les données dans l'interface web, ou en désinstallant l'application avec suppression des données. Contact du paquet : https://github.com/v3nel/tos-pocket-id/issues.
