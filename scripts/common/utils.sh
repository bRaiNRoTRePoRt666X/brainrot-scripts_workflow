#!/bin/bash
# Brainrot shared utils — every script sources this

BRAINROT_LOG="/tmp/brainrot.log"

logbrain() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] BRAINROT: $1" | tee -a "$BRAINROT_LOG"
  echo "🧠 $1"
}

check_env() {
  if [ -z "$BRAINROT_API_KEY" ]; then
    logbrain "ERROR: BRAINROT_API_KEY missing. Empire down."
    exit 1
  fi
  logbrain "Env check passed. We are legion."
}

export -f logbrain check_env
