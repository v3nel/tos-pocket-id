# Pocket ID for TOS 7 App Center

Packaging repository: **tos-pocket-id** — https://github.com/v3nel/tos-pocket-id

This tree builds two TerraMaster TOS 7 App Center Docker packages for [Pocket ID](https://github.com/pocket-id/pocket-id), a self-hosted OpenID Connect and OAuth 2.0 provider that signs users in to your other self-hosted apps with passkeys instead of passwords. It has a web admin panel for users, groups and OIDC clients, optional LDAP sync and an audit log of sign-ins. One archive per architecture, from the same sources: `x86_64` (AMD64) and `aarch64` (ARM64).

The packaging in this repository (Compose templates, language file, icon, build scripts and this README) is Copyright (c) 2026 Venel, under the MIT License in `LICENSE`. Pocket ID itself remains Copyright (c) 2024, Elias Schneider, BSD-2-Clause. This repository does not vendor the Pocket ID binary. See `NOTICE`.

Package version **2.19.4** (three numeric segments, chapter 4.2.1). The image stays Pocket ID **2.19.3**. `publisher` and every `auth` field are `Venel`. `help` is the privacy policy: https://github.com/v3nel/tos-pocket-id/blob/main/PRIVACY.md. `official` stays the upstream site, https://pocket-id.org. Support for the upstream project: https://github.com/pocket-id/pocket-id/issues.

No `TZ` value is set. Chapter 9 (rule 7) says the container reads the host timezone and that setting `TZ` is not required. `TZ=Asia/Shanghai` in the guide is only an example. The NAS decides the timezone.

Pinned image, Docker Hub only: `pocketid/pocket-id:v2.19.3-distroless`.

| TOS architecture | OCI manifest |
|---|---|
| `x86_64` (linux/amd64) | `sha256:523271bff6390c33f149117915f63a375e49c6856695f3da71f9405954b7bb24` |
| `aarch64` (linux/arm64) | `sha256:803560959d70a29c33970db428e9bfcb46fc16e37fcf93d5580552382845f301` |

Passkeys need HTTPS. The container listens on HTTP port 1411. Put an HTTPS reverse proxy in front of the NAS and set `APP_URL` to the public origin (for example `https://id.example.com`) before creating any passkey. The Compose default `APP_URL=http://localhost:1411` is only for a local trial. On first start, the `pocket-id-key` service (busybox, pinned, UID 65532) creates `data/encryption_key` if the file is missing, then stays healthy. It does not replace an existing key. TOS never runs `scripts/prepare-data.sh`; that script is optional. Compose does not set `HOME`. The distroless image defines `HOME=/home/nonroot` itself. The process does not write there and does not use `/.ollama`.

Build both archives and run the official self-test: `make`. Official self-test on 12 December 2026 (`TOSAppSelfTestingTool` 1.0.3), both archives and both source directories: **check passed: 1 warning**. The only warning is D16. Relative `./` bind mounts are not files inside the four-file archive. Chapter 9.6.4 needs those relative mounts so TOS can delete the data directory when the user asks. The warning is kept.

| Archive | SHA-256 |
|---|---|
| `dist/pocket-id_x86_64.tar.gz` | `c973e6633aefff88a25bb5774a3d19b8c1e2ac9d0be837df8c329220a2e59085` |
| `dist/pocket-id_aarch64.tar.gz` | `4ce372934012e6a28a983f7d5d843cbe4d07a2a8db788da26d81348ae0cc8996` |

The same sums are in `SHA256SUMS`.

This workspace did not publish the repository, did not create a TerraMaster account, and did not submit the packages.

The French documentation below is the full guide: install steps, the chapter 16 checklist, and what was not verified on a real NAS.

---

# Paquet TOS 7 App Center pour Pocket ID

Paquet Docker prêt à être soumis au centre d'applications TerraMaster TOS 7 pour [Pocket ID](https://github.com/pocket-id/pocket-id) (BSD-2-Clause), fournisseur OpenID Connect et OAuth 2.0 qui n'authentifie qu'avec des passkeys. Deux archives sont produites à partir des mêmes sources : une pour `x86_64` (AMD64) et une pour `aarch64` (ARM64).

Le dépôt de packaging s'appelle `tos-pocket-id` et a pour URL https://github.com/v3nel/tos-pocket-id. Cette copie n'a pas été publiée, aucun compte TerraMaster n'a été créé, et rien n'a été soumis.

Guide suivi : [terramaster-tos/tos-app-pkg-tools](https://github.com/terramaster-tos/tos-app-pkg-tools), version du guide **v2.7** (27 mai 2026), en particulier les chapitres 9, 15, 16, 17, 18 et 19. Outil officiel utilisé : `TOSAppSelfTestingTool` **v1.0.3-beta**.

## Ce qui a été construit

Chaque archive `.tar.gz` contient exactement les quatre fichiers exigés par le chapitre 9.2, à la racine :

| Fichier | Rôle |
|---|---|
| `config.ini` | Métadonnées JSON. `application_type` vaut `docker`, `depend` contient `DockerEngine`, `open_path` vaut `true`, `path` vaut `http://${ip}:1411`. |
| `pocket-id.lang` | 26 langues (chapitre 8.5.1). Licence BSD-2-Clause, fonctions principales et exigence HTTPS dans chaque description. |
| `pocket-id.svg` | Icône originale, fond transparent, `viewBox="0 0 512 512"`, moins de 50 Ko et moins de 50 balises. |
| `docker-compose.yml` | Compose 3.8, image épinglée, utilisateur `65532:65532`, port `1411`, volumes de données, `x-app-meta`. |

Sources :

| Chemin | Contenu |
|---|---|
| `package/templates/` | Modèles `config.ini` et `docker-compose.yml` |
| `package/common/` | Fichier de langue et icône, communs aux deux architectures |
| `package/x86_64/` et `package/aarch64/` | Arbres rendus, un par architecture |
| `image-lock.json` | Version, révision Git et empreintes SHA-256 |
| `scripts/build.sh` et `Makefile` | Construction et contrôle |
| `scripts/prepare-data.sh` | Outil facultatif. TOS ne l'exécute pas. Sert seulement à précréer la clé ou à réparer le propriétaire |
| `dist/` | Archives, sommes SHA-256 et rapports de l'outil officiel |
| `LICENSE` | MIT, copyright (c) 2026 Venel, pour le packaging |
| `NOTICE` | Pocket ID reste BSD-2-Clause, copyright (c) 2024, Elias Schneider |
| `SHA256SUMS` | Sommes SHA-256 des deux archives |

L'identifiant d'application est `pocket-id`. La version du paquet est `2.19.4` (un à trois segments numériques, chapitre 4.2.1 ; `2.19.3.1` en a quatre et n'est pas conforme). L'image reste `2.19.3`. Le champ `publisher` et le champ `auth` des 26 langues valent `Venel`. Le champ `help` est le lien direct de la politique de confidentialité : https://github.com/v3nel/tos-pocket-id/blob/main/PRIVACY.md. Le guide ne prévoit pas d'autre champ pour cette URL (`official` reste le site amont https://pocket-id.org). L'assistance amont reste https://github.com/pocket-id/pocket-id/issues dans chaque description. Le champ réservé `license` n'est pas utilisé dans `config.ini` (chapitre 8.4.3).

## Version épinglée et empreintes

Image Docker Hub : `pocketid/pocket-id:v2.19.3-distroless`.

Pocket ID **2.19.3**, révision `c0abd9322d0a67e200434baacc662e9c7cde1389`, résolue le 7 décembre 2026 sur `registry-1.docker.io`. L'étiquette d'image OCI indique `org.opencontainers.image.licenses=BSD-2-Clause` et `org.opencontainers.image.version=2.19.3`. La configuration de l'image distroless porte `User: 65532`. Le Compose force en plus `user: "65532:65532"`.

Les étiquettes `latest`, `v2` et `v2.19.3` (sans le suffixe `-distroless`) désignent une autre image, dont la configuration ne fixe pas d'utilisateur et dont le point d'entrée est `/app/docker/entrypoint.sh`. Elles ne sont pas utilisées. `ghcr.io` n'est pas utilisé.

Chaque paquet épingle le manifeste OCI de son architecture, comme le demande le chapitre 11. L'index multi-architecture `sha256:6a0045a89b80fa6624c091786e7be132a4dde880ca64727a6b019c056b091982` n'est pas celui qui est écrit dans le Compose : il laisserait au démon le choix de l'architecture.

| Architecture TOS | Manifeste épinglé |
|---|---|
| `x86_64` (linux/amd64) | `sha256:523271bff6390c33f149117915f63a375e49c6856695f3da71f9405954b7bb24` |
| `aarch64` (linux/arm64) | `sha256:803560959d70a29c33970db428e9bfcb46fc16e37fcf93d5580552382845f301` |

Sommes SHA-256 des archives (chapitre 11.2, recommandées, non lues par la plateforme au moment de la soumission) :

| Archive | SHA-256 |
|---|---|
| `dist/pocket-id_x86_64.tar.gz` | `c973e6633aefff88a25bb5774a3d19b8c1e2ac9d0be837df8c329220a2e59085` |
| `dist/pocket-id_aarch64.tar.gz` | `4ce372934012e6a28a983f7d5d843cbe4d07a2a8db788da26d81348ae0cc8996` |

Le fichier `SHA256SUMS` à la racine reprend ces deux sommes, avec les noms nus (sans préfixe `dist/`). Contrôle local, le 12 décembre 2026, avec `TOSAppSelfTestingTool` 1.0.3 sur les deux archives et sur les deux répertoires sources : **check passed: 1 warning**. Le seul avertissement est D16 (montages relatifs `./`). Il est conservé : le chapitre 9.6.4 ne supprime les données que pour les chemins que la plateforme résout sous `/Volume*/DockerAppData/pocket-id/`. Rapports : `dist/self-test/`.

Essai du Compose de l'archive, le 12 décembre 2026, sur un dossier de données vierge appartenant à 65532:65532, sans `prepare-data.sh`, dans l'ordre TOS `create` puis `start`. `x86_64` natif et `aarch64` sous QEMU (`uname -m` = `aarch64` dans le conteneur) : les deux conteneurs sont `Up (healthy)` avec 0 redémarrage après trois minutes, `GET /` répond 200, la clé fait 32 octets en mode 600. `down` puis `up` conserve la même clé et `pocket-id.db`. Un dossier `data` en root:root 0755 ne peut pas être écrit par l'UID 65532 : `pocket-id-key` sort avec « Permission denied » et `pocket-id` ne démarre pas. Compose v2 affiche un avertissement : la clé `version` est obsolète. Elle est conservée parce que le chapitre 9 demande un fichier compatible Compose 3.8.

## Construire les archives

```bash
make
```

Le script télécharge `TOSAppSelfTestingTool_amd64` v1.0.3-beta, vérifie son SHA-256 `7d4fdc3ad5515322d1b947f344c293d66df6063a6047b1dbd57d5bdecad11234`, régénère les deux arbres, produit les archives et relance l'outil officiel.

## Installation et essai sur un NAS TOS 7

TOS 7 ne permet pas d'installer à la main une application Docker. Le chapitre 13 et l'outil officiel réservent l'installation réelle (`-i`) à un NAS où DockerEngine est déjà installé. La marche à suivre ci-dessous est celle du guide (chapitres 9.6 et 15).

1. Installer et activer **DockerEngine** depuis le centre d'applications. Le champ `depend` le demande ; la plateforme le propose si besoin.
2. Déposer l'archive qui correspond au processeur du NAS. `uname -m` affiche `x86_64` ou `aarch64`.
3. Sur un NAS de test, l'outil officiel peut faire le contrôle puis l'installation :

```bash
chmod +x TOSAppSelfTestingTool_amd64
sudo ./TOSAppSelfTestingTool_amd64 -c pocket-id_x86_64.tar.gz
sudo ./TOSAppSelfTestingTool_amd64 -i pocket-id_x86_64.tar.gz
```

Sur un NAS ARM, utiliser le binaire `TOSAppSelfTestingTool_arm64` publié avec la même version de l'outil, et l'archive `pocket-id_aarch64.tar.gz`.

4. Démarrer l'application. Aucun script n'est à lancer. TOS n'exécute pas `scripts/prepare-data.sh`. Le service `pocket-id-key` (image `busybox:1.37.0`, UID 65532, épinglée par manifeste) crée `encryption_key` dans le volume de données s'il manque, puis reste démarré et sain. Pocket ID attend cet état (`depends_on` avec `condition: service_healthy`). Le chapitre 9 exige un contrôle de santé sur chaque service et n'affiche l'application comme active que lorsque tous les services sont sains : un init qui se termine (`service_completed_successfully`) laisserait l'application inactive. Le guide ne fournit pas de variable d'installation ni de génération de secret. La clé n'est pas dans le Compose. Si le fichier existe déjà, il n'est pas remplacé. Le conserver : sans lui, la base déjà écrite est illisible. `scripts/prepare-data.sh` reste un outil facultatif, à lancer à la main seulement pour précréer une clé ou réparer un répertoire qui n'est pas inscriptible par l'UID 65532.

5. Tant que l'adresse publique HTTPS n'est pas définitive, laisser `APP_URL=http://localhost:1411`. Le régler avant de créer le moindre passkey (section suivante). L'interface s'ouvre dans un nouvel onglet sur `http://<ip-du-nas>:1411`.
6. Vérifier l'état. Après trois échecs du contrôle de santé, le centre d'applications marque l'application comme non activée (chapitre 9.5). Les journaux sont ceux du pilote Docker `json-file` (10 Mo, 3 fichiers), visibles dans Container Manager.

La plateforme exécute `compose pull`, puis `down`, `create` et `start` (chapitre 9.6.1). Elle ne propose pas de mise à jour pour une application Docker (chapitre 9.6.2) : une nouvelle version se fait en désinstallant puis en réinstallant. Les données sous `/Volume<N>/DockerAppData/pocket-id/` sont conservées si l'utilisateur ne coche pas la suppression des données (chapitre 9.6.4).

### Données, droits et fichiers créés

Le processus tourne avec l'UID et le GID `65532`. L'image distroless ignore `PUID` et `PGID`. Le chapitre 10.3.1 demande, dans ce cas, de mettre dans le Compose l'UID propre à l'image, afin que le `chown` fait par la plateforme au moment du `pull` rende les volumes inscriptibles. Le Compose ne définit pas `HOME`. L'image distroless le fixe elle-même à `/home/nonroot`. Le processus n'y écrit pas et n'utilise pas `/.ollama`. La remarque « HOME non défini pour l'uid 1000:1000 » ne correspond pas à ce paquet : l'UID est 65532.

Les montages du Compose sont relatifs (`./data`, `./cache`). Le chapitre 9.3 les fait résoudre par la plateforme sous `/Volume<N>/DockerAppData/pocket-id/`. Le chapitre 9.6.4 ne supprime, quand l'utilisateur coche la suppression des données, que les chemins de montage qui correspondent à `/Volume*/DockerAppData/<appid>/...`. Un chemin absolu `/Volume1/...` écrit dans le Compose n'est pas la forme que le guide fait résoudre, et des données peuvent rester hors du volume choisi à l'installation. Aucun volume nommé, aucun volume anonyme, aucun fichier hors de ces deux montages.

| Chemin résolu par TOS | Chemin dans le conteneur | Rôle |
|---|---|---|
| `/Volume<N>/DockerAppData/pocket-id/data` (`./data`) | `/app/data` | SQLite, téléversements, clé de chiffrement. Supprimé seulement si l'utilisateur coche la suppression. |
| `/Volume<N>/DockerAppData/pocket-id/cache` (`./cache`) | `/app/cache` | Fichiers temporaires (`TMPDIR`). Supprimé dans le même cas. |

Manifeste des fichiers créés par Pocket ID au runtime (chapitre 12.9.6). Les chemins sont relatifs à `/app`, donc au volume `data`, sauf mention contraire. Ils ont été lus dans la configuration de la version 2.19.3 (`defaultSqliteConnString`, `defaultFsUploadPath`, `GeoLiteDBPath`) et n'ont pas été observés sur un NAS.

| Chemin | Rôle | Créé | Conservation |
|---|---|---|---|
| `data/pocket-id.db` (et fichiers `-wal` / `-shm`) | Base SQLite | Au premier démarrage | Persistante. Ne pas effacer. |
| `data/uploads/` | Fichiers déposés par l'application | À l'usage | Persistante. |
| `data/encryption_key` | Clé créée par `pocket-id-key` s'il manque, lue via `ENCRYPTION_KEY_FILE` | Au premier démarrage | Persistante, mode 600. Non remplacée si elle existe. |
| `data/GeoLite2-City.mmdb` | Base GeoIP, seulement si `MAXMIND_LICENSE_KEY` est ajouté plus tard | Au téléchargement | Régénérable. Aucune clé MaxMind n'est fournie. |
| `/app/cache` (`TMPDIR`) | Temporaires | Pendant l'exécution | Régénérable. Effaçable à l'arrêt. |

Pocket ID écrit ses journaux sur la sortie standard. Aucun dossier partagé TNAS n'est déclaré : une application Docker n'en utilise pas (chapitre 10.6).

| Permission | Justification |
|---|---|
| Réseau : port TCP 1411 | Interface web et protocole OIDC, en HTTP dans le conteneur |
| Système de fichiers : `/Volume<N>/DockerAppData/pocket-id/` | Base SQLite et temporaires |
| Utilisateur système TOS : `pocket-id` | Compte créé par la plateforme (`config.ini`) |
| Utilisateur du conteneur : `65532:65532` | Utilisateur nonroot de l'image distroless |
| Dossier partagé : aucun | Les données restent dans le volume de l'application |

Le port 1414/udp annoncé par l'image pour le runtime interne n'est pas publié sur l'hôte. Aucune capacité n'est ajoutée (`cap_drop: ALL`), `no-new-privileges` est posé, le mode privilégié est absent, `network_mode: host` est absent, et le socket Docker n'est pas monté. La limite déclarée est 1 CPU et 512 Mo.

`TRUST_PROXY` fait confiance aux réseaux privés `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`, `fc00::/7`, ainsi qu'à `127.0.0.1` et `::1`. Un reverse proxy sur le NAS ou sur le LAN peut ainsi transmettre l'adresse réelle du client. `ANALYTICS_DISABLED=true` et `VERSION_CHECK_DISABLED=true` coupent les envois facultatifs vers l'amont. `TZ` n'est pas défini. Le chapitre 9 (§9.3, règle 7) dit que le conteneur lit le fuseau du système hôte et que fixer `TZ` n'est pas exigé. L'exemple `TZ=Asia/Shanghai` du guide est illustratif. Le NAS décide du fuseau ; aucune valeur par défaut n'est écrite dans le Compose.

## HTTPS, APP_URL et passkeys

Les navigateurs ne créent et n'utilisent des passkeys que dans un contexte sécurisé. Pocket ID écoute en HTTP clair sur le port 1411. Il faut donc un reverse proxy HTTPS devant le NAS (Caddy, nginx, Traefik, ou le proxy du NAS), avec un nom de domaine qui pointe vers ce proxy. La documentation amont décrit ce montage : https://pocket-id.org/docs/setup/reverse-proxy.

`APP_URL` doit être exactement l'adresse publique, sans chemin, par exemple `https://id.example.com`. Les passkeys sont liés à ce domaine. Le changer après en avoir créé invalide ces passkeys.

Le guide (chapitre 9.3) décrit le Compose comme un fichier statique, sans assistant d'installation et sans substitution de paramètres pour l'utilisateur. `APP_URL` est donc une variable du Compose, avec la valeur de départ `http://localhost:1411`, qui permet un essai local mais ne convient pas aux passkeys. Pour la modifier :

1. Éditer le Compose installé, sous `<volume>/@apps/DockerEngine/application/pocket-id/docker-compose.yml`.
2. Remplacer `APP_URL`.
3. Recréer le conteneur depuis Container Manager, ou relancer l'application. Un simple redémarrage conserve les variables déjà prises au moment du `create`.

Le même fichier est l'endroit où ajuster `TRUST_PROXY` si le proxy n'est pas dans les plages privées prévues (par exemple un en-tête `CF-Connecting-IP`, via `TRUSTED_PLATFORM`, documenté par Pocket ID).

Le port 1411 n'est pas dans la liste réservée du chapitre 20, annexe B (22, 80, 443, 445, 3306, 5050, 5432, 6379, 8181, 8443). Il est en dehors de la plage recommandée 8000–19999 (chapitre 12.8). Il est conservé parce que c'est le port natif de Pocket ID et le port demandé pour ce paquet. Le contrôle officiel 1.0.3 l'a accepté.

## Liste de contrôle avant soumission (chapitre 16)

À faire par le propriétaire avant d'envoyer le paquet. Les cases « fait ici » décrivent l'état de ce dépôt. Les cases « à faire » ne peuvent pas l'être sans un compte TerraMaster, un dépôt public et un NAS.

### 16.1 Validation automatique

| Contrôle | État |
|---|---|
| `config.ini` est du JSON sans commentaire, validé par `python3` et par l'outil | Fait |
| Champs exigés présents : `id`, `icon`, `publisher`, `exec`, `version`, `help`, `category`, `platform`, `application_type`, `user` | Fait. `low_version` vaut `7.0` |
| `open_path: true` et `path` en `http://${ip}:1411` (rejet `tool-C23` sinon) | Fait |
| `exec: true`, `depend` contient `DockerEngine` | Fait |
| `relation` contient `docker` et `DockerEngine` | Fait, pour l'outil 1.0.3 (code C25). Le chapitre 16.1 dit que la dépendance normative est `depend`, et que le libellé de l'outil est en attente de correction |
| 26 sections de langue, `name` / `auth` / `descript` non vides, UTF-8 sans BOM, fins de ligne LF | Fait |
| Icône SVG au nom de l'identifiant, `viewBox`, fond transparent, taille sous 50 Ko | Fait |
| Identifiant `pocket-id` : ne commence pas par `tos` | Fait |
| Compose analysable, `x-app-meta.web.port` égal au port publié, utilisateur non root sur chaque service | Fait. Deux services : `pocket-id-key` et `pocket-id` |
| Aucun volume nommé. Montages liés relatifs (`./data`, `./cache`), sans commentaire dans `volumes` ni `ports` | Fait. L'outil 1.0.3 émet D16. Conservé pour le chapitre 9.6.4 |

La plateforme ne lit pas le Compose lors des dix contrôles de l'API (chapitre 16.1). Ces points restent des exigences de revue manuelle. L'outil officiel les a néanmoins contrôlés.

### 16.2 Revue manuelle

| Dimension | État |
|---|---|
| Complétude : fichiers, JSON, langues, icône, `help` | Fait dans le paquet |
| Disponibilité : installation, démarrage, arrêt, désinstallation, sur les deux architectures | À faire sur un NAS. `-i` n'a pas été exécuté |
| Sécurité : pas de secret en clair, pas de root, pas de mode privilégié, pas de `network_mode: host`, image Docker Hub, pas de capacité ajoutée | Fait dans le Compose. Analyse Trivy / `docker scan` non exécutée |
| Conformité : description alignée sur le logiciel, licence déclarée, pas de collecte imposée (`ANALYTICS_DISABLED`) | Fait dans les textes. Le dépôt doit être public pour la revue (chapitre 15.2) ; celui-ci est resté privé |

### 16.4 Motifs de rejet immédiat

| Motif | État dans ce paquet |
|---|---|
| Exécution en root | Utilisateur du conteneur `65532:65532`, utilisateur TOS `pocket-id` |
| `privileged` | Absent |
| `network_mode: host` | Absent |
| Code malveillant | Le paquet ne contient que métadonnées, Compose, langue et icône. Le binaire est l'image amont épinglée |
| Identifiant déjà pris | À vérifier sur la plateforme. Voir les questions ouvertes |
| Langue avec `name`, `auth` ou `descript` vide | Aucune |
| `config.ini` avec apostrophes simples ou commentaires | JSON seul |
| Architecture du paquet différente de `platform` | Une archive par architecture, manifeste correspondant |

### 16.5 Motifs fréquents qui concernent ce paquet

| Rang | Sujet | Réponse |
|---|---|---|
| 3 | Image hors Docker Hub | `pocketid/pocket-id` sur Docker Hub, étiquette de version fixe plus manifeste SHA-256 |
| 4 | Dépôt non public | À rendre public par le propriétaire, puis Release GitHub ou Gitee. La plateforme ne prend les paquets que depuis une Release (chapitre 15) |
| 7 | Icône | SVG, `viewBox` 0 0 512 512, chemin `icon` = `/images/icons/pocket-id.svg` |
| 9 | Port et persistance | 1411 hors liste réservée. Données en montages liés sous `DockerAppData/pocket-id` |
| 13 et 15 | Privilèges et réseau hôte | Absents |

### Chapitres 15, 17, 18 et 19

- Chapitre 15 : créer l'application sur la plateforme avec l'identifiant `pocket-id`, le type Docker, une architecture, et l'URL du dépôt public. Soumettre ensuite chaque archive depuis une Release. Le numéro de version lu est `2.19.4`, celui de `config.ini`. L'image reste Pocket ID 2.19.3. Les deux architectures sont deux applications, ou deux fiches, parce que `platform` n'accepte qu'une valeur.
- Chapitre 17 : pas de mise à jour Docker intégrée. Documenter les notes de version dans `release_note` à chaque envoi. Garder les Release disponibles. En cas de retrait, les ressources restent utiles 60 jours aux installations existantes.
- Chapitre 18 : le lien de don est facultatif et se configure dans le profil développeur, pas dans le paquet. Aucun lien n'a été ajouté. Le logiciel n'est pas payant.
- Chapitre 19 : l'identifiant ne pourra plus changer après création. Le port 1411 est documenté. La version est numérique, `2.19.4` (trois segments), avec `"beta": false`.

## Ce qui n'a pas pu être vérifié

- Aucun NAS TOS 7 n'était disponible. L'installation `-i`, le `chown` fait par la plateforme, l'ouverture depuis le bureau TOS, l'arrêt depuis le centre d'applications et la désinstallation avec suppression des données n'ont pas été exécutés.
- Les deux images ont été lancées ici, hors TOS, avec le Compose de l'archive seule (voir plus haut). `aarch64` a tourné sous QEMU, pas sur un CPU ARM.
- Le chapitre 10.3.1 indique que le propriétaire exact appliqué par la plateforme aux répertoires précréés n'est pas encore confirmé par TerraMaster. Un dossier `data` en root:root 0755 n'est pas inscriptible par 65532 : le service de clé échoue et Pocket ID ne démarre pas. La correction, si la plateforme n'a pas fait le `chown`, est `chown -R 65532:65532` sur `DockerAppData/pocket-id`.
- Le chapitre 9 décrit une réécriture des chemins de montage vers le volume choisi à l'installation. Le Compose utilise des chemins relatifs pour que cette réécriture, puis la suppression du chapitre 9.6.4, portent sur le bon volume. L'outil 1.0.3 avertit (D16) que ces chemins ne sont pas des fichiers du paquet. Le cas d'une installation sur Volume2 n'a pas été observé sur un NAS.
- `docker scan` et Trivy n'ont pas été lancés sur l'image.
- L'unicité de l'identifiant `pocket-id` sur le centre d'applications n'a pas été interrogée : cela demande un compte développeur, qui n'a pas été créé.
- La qualité des traductions autres que le français et l'anglais n'a pas été relue par un locuteur. Le chapitre 8.5.8 prévoit une vérification au moins de `zh-cn` et `en-us`.

## Questions ouvertes pour le propriétaire

1. Tranché : `publisher` et `auth` valent `Venel` dans `config.ini` et dans les 26 langues. Le nom affiché du compte développeur TerraMaster devra correspondre, selon le chapitre 15.
2. L'identifiant `pocket-id` est-il encore libre sur la plateforme ? Il ne pourra plus être changé ensuite, et il ne doit pas commencer par `tos`.
3. Le port 1411, natif et hors liste réservée, est en dehors de la plage recommandée 8000–19999. Faut-il le conserver tel quel pour la revue ?
4. Tranché : le dépôt de packaging s'appelle `tos-pocket-id`, URL https://github.com/v3nel/tos-pocket-id. Il doit être public et les archives doivent être des pièces jointes de Release (chapitre 15). La publication n'a pas été faite depuis cet espace de travail.
5. Faut-il un lien de don HTTPS dans le profil développeur (chapitre 18) ? Il est facultatif.
6. Le compte qui publiera le dépôt doit avoir la double authentification, selon le chapitre 11.2.
7. `allow_open_in_mobile` vaut `false`. L'interface de Pocket ID fonctionne dans un navigateur mobile, mais le guide demande de ne l'activer que si l'authentification hors de l'application TNAS est assumée. Faut-il le passer à `true` ?
