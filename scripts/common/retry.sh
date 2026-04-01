#!/bin/bash
# 🧠 Brainrot Advanced Retry Wrapper — exponential backoff + jitter
# Usage: ./retry.sh <max_attempts> <command...>

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/utils.sh"

MAX_ATTEMPTS=${1:-3}
shift

retry() {
  local attempt=1
  local delay=1
  local max_delay=60
  
  while [ $attempt -le $MAX_ATTEMPTS ]; do
    logbrain "Retry attempt $attempt/$MAX_ATTEMPTS for: $*"
    
    # Run the command
    if "$@"; then
      logbrain "✅ Success on attempt $attempt"
      return 0
    fi
    
    local status=$?
    logbrain "⚠️  Attempt $attempt failed with exit code $status"
    
    # Check if we have more attempts
    if [ $attempt -lt $MAX_ATTEMPTS ]; then
      # Exponential backoff + jitter (0-1000ms random)
      jitter=$((RANDOM % 1000))
      sleep_time=$((delay + jitter / 1000))
      
      # Cap max delay
      if [ $sleep_time -gt $max_delay ]; then
        sleep_time=$max_delay
      fi
      
      logbrain "⏳ Sleeping for ${sleep_time}s before retry..."
      sleep $sleep_time
      
      # Double the delay for next time (exponential backoff)
      delay=$((delay * 2))
    fi
    
    attempt=$((attempt + 1))
  done

  logbrain "❌ All $MAX_ATTEMPTS attempts failed. Empire still standing."
  return 1
}

retry "$@"
