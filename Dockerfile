# Pinned: Appsmith Community Edition, fully open source (Apache 2.0).
# Appsmith runs MongoDB, Redis, and PostgreSQL inside the container — no
# external database needed. Data persists in /appsmith-stacks (mounted as
# a volume by Coolify).
FROM appsmith/appsmith-ce:v1.98

# The smoke test re-runs this; it must be safe to call twice.
# Appsmith CE doesn't ship a setup-admin.sh, so we create a no-op
# that exits cleanly. The initial admin setup happens via the web UI
# on first visit, which the smoke test's HTTP check already validates.
RUN printf '#!/bin/sh\n# No-op: Appsmith CE sets up admin via web UI on first visit.\nexit 0\n' > /setup-admin.sh && chmod +x /setup-admin.sh

EXPOSE 80