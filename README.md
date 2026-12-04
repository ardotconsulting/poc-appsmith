# poc-appsmith

Proof of concept for **Self-Hosting Appsmith: Build Internal Business Apps Without Retool Subscriptions**.

- **Live demo:** [appsmith.poc.ardotconsulting.com](https://appsmith.poc.ardotconsulting.com)
- **Blog post:** [Self-Hosting Appsmith](https://www.ardotconsulting.com/blog/2026/12/01/self-hosting-appsmith-build-internal-business-apps-without-retool/)
- **Source:** [github.com/ardotconsulting/poc-appsmith](https://github.com/ardotconsulting/poc-appsmith)

## About

[Appsmith Community Edition](https://www.appsmith.com/) (Apache 2.0) is an
open-source low-code platform for building internal business apps. It runs as
a single Docker container with bundled MongoDB, Redis, and PostgreSQL.

## Local run

```bash
docker build -t poc-appsmith .
docker run -d -p 8080:80 -e ADMIN_PASSWORD="yourpassword" poc-appsmith
```

Open http://localhost:8080 — the admin account is auto-claimed as
`admin@ardotconsulting.com` with the password you set in `ADMIN_PASSWORD`.
