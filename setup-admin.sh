#!/bin/sh
# setup-admin.sh - Auto-claim Appsmith CE super admin on first deploy.
# Runs inside the container after each deploy (Coolify post_deploy hook).
# Idempotent: does nothing if admin already exists.
#
# Appsmith CE's super admin setup endpoint is POST /api/v1/users/super
# with form-encoded data and requires an XSRF-TOKEN cookie + X-XSRF-TOKEN header.

set -e

ADMIN_EMAIL="admin@ardotconsulting.com"
ADMIN_NAME="ARDOT Admin"
ADMIN_PASSWORD="${ADMIN_PASSWORD:-changeme}"

# Wait for Appsmith to be ready
echo "Waiting for Appsmith to start..."
for i in $(seq 1 60); do
  if wget -q -O /dev/null http://localhost/api/v1/health 2>/dev/null; then
    echo "Appsmith is ready."
    break
  fi
  sleep 2
done

# Check if super admin already exists
# GET /api/v1/users/super returns 401 if not authenticated (admin exists)
# or a different response if no admin exists yet
STATUS=$(wget -q -O /dev/null --server-response http://localhost/api/v1/users/super 2>&1 | awk '/HTTP/{print $2}')
if [ "$STATUS" = "401" ]; then
  echo "Super admin already exists (got 401). Checking if it's ours..."
  # Try to get CSRF token and login
  wget -q --save-cookies /tmp/cookies.txt --keep-session-cookies -O /dev/null http://localhost/api/v1/csrf/token 2>/dev/null || true
  XSRF_TOKEN=$(grep XSRF-TOKEN /tmp/cookies.txt 2>/dev/null | awk '{print $NF}')
  if [ -n "$XSRF_TOKEN" ]; then
    # Try to login with our credentials
    LOGIN_resp=$(wget -q -O - --load-cookies /tmp/cookies.txt       --header="X-XSRF-TOKEN: $XSRF_TOKEN"       --header="Content-Type: application/x-www-form-urlencoded"       --header="Origin: http://localhost"       --post-data="username=${ADMIN_EMAIL}&password=${ADMIN_PASSWORD}"       http://localhost/api/v1/login 2>/dev/null || echo "LOGIN_FAILED")
    if echo "$LOGIN_resp" | grep -q '"success":true'; then
      echo "Login successful with our credentials. Admin already claimed."
      exit 0
    fi
  fi
  echo "Super admin exists but login failed (may not be ours). Skipping."
  exit 0
fi

echo "No super admin found. Attempting to create one..."

# Get CSRF token (the 401 response still sets the XSRF-TOKEN cookie)
wget -q --save-cookies /tmp/cookies.txt --keep-session-cookies -O /dev/null http://localhost/api/v1/csrf/token 2>/dev/null || true
XSRF_TOKEN=$(grep XSRF-TOKEN /tmp/cookies.txt 2>/dev/null | awk '{print $NF}')

if [ -z "$XSRF_TOKEN" ]; then
  echo "ERROR: Could not get XSRF token. Skipping admin setup."
  exit 0
fi

echo "Got XSRF token. Creating super admin..."

# Create the super admin
RESP=$(wget -q -O - --load-cookies /tmp/cookies.txt   --header="X-XSRF-TOKEN: $XSRF_TOKEN"   --header="Content-Type: application/x-www-form-urlencoded"   --header="Origin: http://localhost"   --post-data="name=${ADMIN_NAME}&email=${ADMIN_EMAIL}&password=${ADMIN_PASSWORD}&confirmPassword=${ADMIN_PASSWORD}&source=FORM"   http://localhost/api/v1/users/super 2>/dev/null || echo "CREATE_FAILED")

if echo "$RESP" | grep -q '"success":true'; then
  echo "Super admin created successfully: ${ADMIN_EMAIL}"
elif echo "$RESP" | grep -q '"success":false'; then
  echo "Super admin creation returned error: $RESP"
  # Might already exist
  exit 0
elif [ "$RESP" = "CREATE_FAILED" ]; then
  echo "Super admin creation request failed."
  exit 0
else
  echo "Unexpected response: $RESP"
  exit 0
fi
