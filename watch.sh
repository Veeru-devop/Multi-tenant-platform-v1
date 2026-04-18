#!/bin/ash
echo "Initializing GitOps CI/CD Watcher Container..."
# Install required packages for matching Git Commits, running bash, and zipping
apk add --no-cache bash zip git > /dev/null

# Docker treats mounted git repositories as dubious by default because of the owner mismatch. Mitigating:
git config --global --add safe.directory /app

echo "=========================================="
echo " GitHub Actions Emulator is active!       "
echo " Monitoring /app for latest git commits!  "
echo "=========================================="

LAST_COMMIT=""

while true; do
  # Bypass filesystem events and natively poll the local git tree just like GitHub Actions
  if [ -d "/app/.git" ]; then
    CURRENT_COMMIT=$(git rev-parse HEAD 2>/dev/null || echo "")

    if [ -z "$LAST_COMMIT" ] && [ -n "$CURRENT_COMMIT" ]; then
      LAST_COMMIT="$CURRENT_COMMIT"
    fi
    
    if [ -n "$CURRENT_COMMIT" ] && [ "$CURRENT_COMMIT" != "$LAST_COMMIT" ]; then
      echo "[$(date)] Webhook Simulation: New Commit Detected ($CURRENT_COMMIT)!"
      LAST_COMMIT="$CURRENT_COMMIT"
      
      echo "Triggering CI/CD Pipeline pipeline.sh..."
      bash ./pipeline.sh
    fi
  fi

  sleep 3 # Poll every 3 seconds
done
