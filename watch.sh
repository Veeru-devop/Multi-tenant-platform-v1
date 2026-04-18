#!/bin/ash
echo "Initializing GitOps CI/CD Push Watcher Container..."
# Install required packages for matching Git Commits, running bash, and zipping
apk add --no-cache bash zip git > /dev/null

# Docker treats mounted git repositories as dubious by default because of the owner mismatch. Mitigating:
git config --global --add safe.directory /app
git config --global --add safe.directory /app/.github-remote.git

echo "=========================================="
echo " GitHub Actions Emulator is active!       "
echo " Monitoring 'git push origin master'      "
echo "=========================================="

LAST_PUSH=""

while true; do
  # Poll the remote repository server for pushes (bypassing local unpushed commits)
  if [ -d "/app/.github-remote.git" ]; then
    # Grab the commit hash that resides on the server branch 'master'
    CURRENT_PUSH=$(git ls-remote origin -h refs/heads/master 2>/dev/null | awk '{print $1}')

    if [ -z "$LAST_PUSH" ] && [ -n "$CURRENT_PUSH" ]; then
      LAST_PUSH="$CURRENT_PUSH"
    fi
    
    if [ -n "$CURRENT_PUSH" ] && [ "$CURRENT_PUSH" != "$LAST_PUSH" ]; then
      echo "[$(date)] Webhook Simulation: New Push Detected on Server ($CURRENT_PUSH)!"
      LAST_PUSH="$CURRENT_PUSH"
      
      echo "Triggering CI/CD Pipeline pipeline.sh..."
      bash ./pipeline.sh
    fi
  fi

  sleep 3 # Poll every 3 seconds
done
