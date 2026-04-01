#!/bin/bash
# 🧠 Brainrot Circuit Breaker — prevents cascade doom
# States: CLOSED (normal), OPEN (fail-fast), HALF_OPEN (test recovery)
# Persists in /tmp/brainrot_circuits/circuit_${SERVICE}.json (workflow-safe)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CIRCUIT_DIR="/tmp/brainrot_circuits"
mkdir -p "$CIRCUIT_DIR"

# Source dependencies
source "$SCRIPT_DIR/utils.sh"

circuit_protected_call() {
  local service="$1"
  local max_failures="${2:-5}"
  local timeout_sec="${3:-60}"
  shift 3
  local command="$@"
  
  local state_file="${CIRCUIT_DIR}/circuit_${service}.json"
  
  logbrain "Circuit breaker check for $service (max_fail=$max_failures, timeout=$timeout_sec)"

  # Load or init state (default CLOSED)
  if [ ! -f "$state_file" ]; then
    echo '{"state":"CLOSED","failures":0,"last_failure":0}' > "$state_file"
  fi
  
  # Parse state file
  local state=$(grep -o '"state":"[^"]*"' "$state_file" | cut -d'"' -f4)
  local failures=$(grep -o '"failures":[0-9]*' "$state_file" | cut -d':' -f2)
  local last_failure=$(grep -o '"last_failure":[0-9]*' "$state_file" | cut -d':' -f2)
  local now=$(date +%s)

  # Timeout recovery from OPEN → HALF_OPEN
  if [ "$state" = "OPEN" ] && [ $((now - last_failure)) -gt $timeout_sec ]; then
    state="HALF_OPEN"
    logbrain "🟡 Circuit $service → HALF_OPEN (timeout recovery)"
    echo "{\"state\":\"HALF_OPEN\",\"failures\":0,\"last_failure\":$now}" > "$state_file"
  fi

  # OPEN state = fail fast
  if [ "$state" = "OPEN" ]; then
    logbrain "❌ Circuit $service OPEN — failing fast. Empire protected."
    return 1
  fi

  # Execute command (with built-in retry for HALF_OPEN test)
  local retry_count=1
  if [ "$state" = "HALF_OPEN" ]; then
    retry_count=1  # Single test call
  else
    retry_count=2  # Normal retry
  fi
  
  logbrain "Executing: $command (retry x$retry_count)"
  
  local attempt=1
  local status=1
  while [ $attempt -le $retry_count ]; do
    if "$command"; then
      status=0
      break
    fi
    attempt=$((attempt + 1))
    if [ $attempt -le $retry_count ]; then
      sleep 1
    fi
  done

  # Handle result
  if [ $status -eq 0 ]; then
    if [ "$state" = "HALF_OPEN" ]; then
      logbrain "✅ Circuit $service recovered → CLOSED"
      echo '{"state":"CLOSED","failures":0,"last_failure":0}' > "$state_file"
    fi
    return 0
  else
    failures=$((failures + 1))
    local new_state="$state"
    
    if [ $failures -ge $max_failures ]; then
      new_state="OPEN"
      logbrain "🚨 Circuit $service tripped to OPEN after $failures failures"
    fi
    
    echo "{\"state\":\"$new_state\",\"failures\":$failures,\"last_failure\":$now}" > "$state_file"
    return 1
  fi
}

# Main execution: if called with args, run circuit_protected_call
if [ $# -gt 0 ]; then
  circuit_protected_call "$@"
fi
