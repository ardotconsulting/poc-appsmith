#!/bin/sh
# Idempotent: claims the Appsmith admin account via POST /api/v1/users/super.
# Does nothing if setup is already complete.
set -e

# Wait for Appsmith to answer
for i in $(seq 1 60); do
  code=$(curl -s -o /dev/null -w '%{http_code}' http://localhost:80/ || true)
  if [ "$code" -ge 200 ] && [ "$code" -lt 500 ]; then
    break
  fi
  sleep 5
done

# Try to claim admin via the setup API (form-encoded, not JSON)
response=$(curl -s -w '\n%{http_code}' -X POST \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "name=Admin&email=admin@ardotconsulting.com&password=${ADMIN_PASSWORD}" \
  http://localhost:80/api/v1/users/super || true)

code=$(echo "$response" | tail -1)
body=$(echo "$response" | head -n -1)

if [ "$code" -ge 200 ] && [ "$code" -lt 300 ]; then
  echo "Admin claimed successfully."
  exit 0
fi

# 409 or 400 means setup is already done — that's fine
if [ "$code" = "409" ] || [ "$code" = "400" ]; then
  echo "Setup already complete (HTTP $code). Skipping."
  exit 0
fi

echo "Admin claim failed with HTTP $code: $body"
exit 1
