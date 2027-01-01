# albedo-auth

Albedo's deployment of [eXplosion](https://github.com/pulbhaba/eXplosion), the self-hosted
OAuth 2 and OpenID Connect identity provider. This repository holds only Albedo's settings; the
service itself comes from a pinned eXplosion release.

## Contents

| Path | Purpose |
| --- | --- |
| `EXPLOSION_VERSION` | The eXplosion release tag this configuration is tested with. |
| `config/application-albedo.properties` | The `albedo` profile: the three OAuth clients (`albedo-client`, `albedo-mobile`, `albedo-cli`), Albedo roles, branding and email subjects. |
| `config/application-dev.properties` | Local development fallbacks (web client secret, frontend dev server origins), read only with the `dev` profile. |
| `config/albedo-banner.txt` | Startup banner. |
| `Dockerfile` | Runtime image: downloads the pinned eXplosion jar, verifies its checksum and adds `config/`. |
| `scripts/package-release.sh` | Builds the release archive that albedo-infrastructure deploys. |
| `scripts/run-dev.sh` | Runs a local eXplosion checkout with this configuration. |

## How the configuration is loaded

eXplosion is a Spring Boot application. Spring Boot reads `./config/` relative to the working
directory, so with the files in `/app/config` next to `/app/app.jar` the `albedo` profile applies
whenever it is active:

```bash
SPRING_PROFILES_ACTIVE=prod,albedo java -jar app.jar
```

From another directory, pass `--spring.config.additional-location=file:/path/to/config/` and set
`ALBEDO_CONFIG_DIR=/path/to/config` for the banner.

Without the `albedo` profile eXplosion registers no OAuth client.

## Settings

The profile keeps the environment variables Albedo deployments already use:

| Variable | Default | Notes |
| --- | --- | --- |
| `APP_AUTH_CLIENT_ID` | `albedo-client` | Web client. |
| `APP_AUTH_CLIENT_SECRET` | none (dev: `albedo-secret`) | Required outside `dev`; at least 16 characters in production. |
| `APP_AUTH_CLIENT_REDIRECT_URI` | `http://127.0.0.1:8080/login/oauth2/code/albedo-client` | |
| `APP_AUTH_CLIENT_SCOPES` | `openid,profile,read,write` | |
| `APP_AUTH_MOBILE_CLIENT_ID` | `albedo-mobile` | Public client, Authorization Code + PKCE. |
| `APP_AUTH_MOBILE_REDIRECT_URIS` | `org.akbo.albedo.novels:/oauth2redirect` | |
| `APP_AUTH_MOBILE_SCOPES` | `read,write` | |
| `APP_AUTH_CLI_CLIENT_ID` | `albedo-cli` | Public client, loopback redirect on any port. |
| `APP_AUTH_CLI_REDIRECT_URIS` | `http://127.0.0.1/callback` | |
| `APP_AUTH_CLI_SCOPES` | `read,write` | |
| `APP_AUTH_CORS_ALLOWED_ORIGINS` | none (dev: `http://localhost:8081,http://127.0.0.1:8081`) | The web frontend's public origin; required in production. |
| `APP_AUTH_MFA_ISSUER` | `Albedo` | Name shown in authenticator apps. |

All clients keep the username as the token subject (`subject-type=username`), which Albedo
services and data are keyed on. Roles: `ROLE_ADMIN`, `ROLE_USER`, `ROLE_EDITOR` (requestable)
and `ROLE_POWER_USER` (reserved).

Everything else (issuer, signing key, MFA encryption key, `ENCRYPT_SECRET`, `ENCRYPT_SALT`,
database, mail, social login) is eXplosion configuration; see its
[configuration reference](https://github.com/pulbhaba/eXplosion/blob/dev/docs/15_Configuration_and_Deployment_Reference_v1.md).
With the `prod` profile eXplosion refuses to start while a development fallback is in use.

## Local development

```bash
scripts/run-dev.sh            # uses ../../../eXplosion (a checkout next to the Albedo workspace)
scripts/run-dev.sh ~/src/eXplosion
```

The Albedo workspace's `infrastructure/docker-compose.yml` builds this repository's `Dockerfile`, so
it runs the release in `EXPLOSION_VERSION`, and mounts `config/` into the container.

## Releases

1. Update `EXPLOSION_VERSION` when moving to a new eXplosion release and check its upgrade notes.
2. Tag the release (`vX.Y.Z`) and package it:

   ```bash
   scripts/package-release.sh vX.Y.Z
   gh release create vX.Y.Z dist/albedo-auth-vX.Y.Z.tar.gz dist/albedo-auth-vX.Y.Z.tar.gz.sha256 --verify-tag
   ```

3. Set `AUTH_VERSION=vX.Y.Z` in albedo-infrastructure. Its `docker/auth.Dockerfile` downloads
   the archive, verifies the checksum, then downloads and verifies the eXplosion jar named in
   `EXPLOSION_VERSION`.

## License

Apache License 2.0. See [LICENSE](LICENSE).
