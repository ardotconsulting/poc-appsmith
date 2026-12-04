# poc-appsmith

Proof of concept for the ARDOT Consulting blog post: **[Self-Hosting Appsmith: Build Internal Business Apps Without Retool Subscriptions](https://www.ardotconsulting.com/blog/2026/12/01/self-hosting-appsmith-build-internal-business-apps-without-retool/)**

## What This Is

A live demo of [Appsmith](https://github.com/appsmith/appsmith) — an open-source, low-code platform for building internal business apps (admin panels, dashboards, forms, CRUD interfaces) without per-user SaaS pricing.

Appsmith Community Edition runs as a single container with MongoDB, Redis, and PostgreSQL embedded — no external database needed. Data persists in `/appsmith-stacks`.

## Try It Live

🟢 **Live demo:** [https://appsmith.poc.ardotconsulting.com](https://appsmith.poc.ardotconsulting.com)

## Run Locally

```bash
docker build -t poc-appsmith .
docker run -d --name appsmith -p 8080:80 -v appsmith-stacks:/appsmith-stacks --restart unless-stopped poc-appsmith
```

Then open `http://localhost:8080` in your browser. On first visit you'll set up the admin account.

## Why Appsmith?

- **Open source** (Apache 2.0 license)
- **No per-user pricing** — unlimited users, unlimited apps
- **Single container** — MongoDB, Redis, PostgreSQL embedded
- **Connects to** PostgreSQL, MySQL, MongoDB, Redis, REST APIs, GraphQL
- **Drag-and-drop** app builder with JavaScript for logic
- **Self-hosted** — your data never leaves your server

## Source

- [Blog post](https://www.ardotconsulting.com/blog/2026/12/01/self-hosting-appsmith-build-internal-business-apps-without-retool/)
- [Appsmith on GitHub](https://github.com/appsmith/appsmith)
- [POC source code](https://github.com/ardotconsulting/poc-appsmith)

---

*Part of ARDOT Consulting's "eat our own dog food" series — we implement the open source tools we write about.*
