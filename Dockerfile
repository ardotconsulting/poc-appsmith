# Pinned: Appsmith Community Edition, fully open source (Apache 2.0).
# Appsmith runs MongoDB, Redis, and PostgreSQL inside the container — no
# external database needed. Data persists in /appsmith-stacks (mounted as
# a volume by Coolify).
FROM appsmith/appsmith-ce:v1.98

# setup-admin.sh auto-claims the super admin via the internal API.
# Runs as post_deploy hook (Coolify runs it inside the container after each deploy).
COPY setup-admin.sh /setup-admin.sh
RUN chmod +x /setup-admin.sh

EXPOSE 80
