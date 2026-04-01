# 🧠 Brainrot Error Handling Strategy — Full Resilience Suite

**Version:** 666.4.0  
**Philosophy:** Retry smarter, circuit-break cascades, fail loud. Zero silent failures. Empire never melts down.

---

## Full Resilience Stack

| Layer | Tool | Purpose |
|-------|------|---------|
| 1. Retry | `retry.sh` | Exponential backoff + jitter for transient failures |
| 2. Circuit Breaker | `circuit_breaker.sh` | Stop cascading failures across services |
| 3. Artifacts | GitHub Actions | Upload logs/outputs for post-mortem |
| 4. Alerts | `brainrot-failure` dispatch | Cross-repo notifications |
| 5. Rollback | gh-pages revert | Deploy recovery |

---

## Circuit Breaker Strategy Matrix

| Service / Step | Max Failures | Timeout (sec) | Trigger Condition | Recovery Path | Fallback Action |
|----------------|--------------|---------------|-------------------|---------------|-----------------|
| Creative (storyboard) | 5 | 120 | API / script crash x5 | Half-Open after timeout | Mock storyboard.md |
| VFX (render_pipeline) | 3 | 300 | Blender / numpy crash x3 | Half-Open + mock frame | Static neon frame |
| Report (daily) | 5 | 60 | Deploy / gh-pages fail x5 | Half-Open on next dispatch | Cached index.md |
| Cross-repo Dispatch | 4 | 180 | PAT token / network fail | Auto-retry in half-open | Create GitHub Issue |
| CI Lint | 4 | 60 | Lint failures x4 | Half-Open after 1min | Block PR |

---

## Circuit States

| State | Behavior | Transition |
|-------|----------|------------|
| **CLOSED** | Normal ops, track failures | → OPEN on max_failures |
| **OPEN** | Fail-fast, reject all calls | → HALF_OPEN after timeout |
| **HALF_OPEN** | Test single call | → CLOSED on success, → OPEN on failure |

---

## Circuit Breaker Flow

```mermaid
flowchart TD
    Call[Protected Call] --> StateCheck{State?}
    StateCheck -->|CLOSED| Execute[Run Command + Retry]
    Execute --> Success{OK?}
    Success -->|Yes| ClosedReset[CLOSED + reset failures]
    Success -->|No| FailCount[failures++]
    FailCount --> Trip{Trip threshold?}
    Trip -->|Yes| OpenTrip[OPEN + log + alert]
    Trip -->|No| StayClosed[CLOSED]
    
    StateCheck -->|OPEN| FailFast[❌ FAIL FAST + return 1]
    StateCheck -->|HALF_OPEN| TestCall[Run Once]
    TestCall --> Recover{OK?}
    Recover -->|Yes| RecoverClosed[CLOSED + full recovery]
    Recover -->|No| ReOpen[OPEN again]
    
    style OpenTrip fill:#FF0000,stroke:#fff,color:#fff
    style RecoverClosed fill:#00FF00
    style FailFast fill:#FF4444,stroke:#fff
```

---

## Retry Strategy Matrix (Recap)

| Dept / Step | Max Attempts | Base Delay | Jitter | Conditionals | Fallback |
|-------------|--------------|------------|--------|--------------|----------|
| Creative (storyboard) | 3 | 1s | 1s | Retry only on API 5xx | Mock storyboard |
| VFX (render_pipeline) | 2 | 5s | 2s | Skip Blender crash → numpy | Mock render frame |
| Report (daily) | 5 | 2s | 1s | Always retry on network | Cached report |
| CI Lint | 1 | — | — | No retry (fail fast) | Block PR |

---

## Detailed Error Flows by Stage

| Stage | Failure Trigger | Retry | Circuit Breaker | Fallback | Notification | Artifact | Rollback? |
|-------|-----------------|-------|-----------------|----------|--------------|----------|-----------|
| Creative Pipeline | `generate_storyboard.sh` fails | 3 attempts | 5 failures → OPEN (120s) | Mock storyboard | Yes | `storyboard-attempts.zip` | No |
| VFX Orchestrator | `render_pipeline.py` / Blender crash | 2 attempts | 3 failures → OPEN (300s) | Mock render | Yes | `vfx-failed-frames.zip` | Partial |
| Report666 Deploy | `daily_brainrot.sh` fails | 5 attempts | 5 failures → OPEN (60s) | Cached report | Yes | `report-failure-logs.zip` | Yes |
| CI Lint All | Any lint/test fails | No retry | 4 failures → OPEN (60s) | Block PR | Yes | `lint-report.txt` | No |

---

## Usage Examples

### Circuit Breaker (any script)
```bash
source "$(dirname "$0")/../common/circuit_breaker.sh"
circuit_protected_call "vfx-render" 3 300 "python scripts/vfx/render_pipeline.py --input ..."
```

### Retry Wrapper (any script)
```bash
source "$(dirname "$0")/../common/retry.sh"
retry 3 python scripts/creative/sync_graphics.py --output ./graphics
```

### Combined (Circuit + Retry)
```bash
# Circuit breaker handles state, retry.sh handles transient failures
source scripts/common/circuit_breaker.sh
circuit_protected_call "creative-sync" 5 120 "python scripts/creative/sync_graphics.py"
```

---

## Testing Resilience

```bash
# Test circuit breaker trip
for i in {1..6}; do
  ./scripts/common/circuit_breaker.sh "test-service" 5 10 "false"
done
# → Circuit should trip to OPEN

# Test retry with guaranteed failure
./scripts/common/retry.sh 3 false
# → 3 attempts with exponential backoff

# Test recovery (wait for timeout, then succeed)
./scripts/common/circuit_breaker.sh "test-recovery" 2 5 "false"  # Trip it
sleep 6  # Wait for timeout
./scripts/common/circuit_breaker.sh "test-recovery" 2 5 "true"   # Should recover
```

---

## Backoff Calculation (Retry)

| Attempt | Base Delay | Jitter Range | Total Sleep |
|---------|------------|--------------|-------------|
| 1 → 2 | 1s | 0-1s | 1-2s |
| 2 → 3 | 2s | 0-1s | 2-3s |
| 3 → 4 | 4s | 0-1s | 4-5s |
| 4 → 5 | 8s | 0-1s | 8-9s |
| 5 → 6 | 16s | 0-1s | 16-17s (capped at 60s) |

**Max total wait for 5 attempts:** ~31-36 seconds

---

## Secrets & Security

| Secret | Scope | Used For |
|--------|-------|----------|
| `PAT_TOKEN` | repo (issues, contents, workflows) | Cross-repo failure dispatches |
| `GITHUB_TOKEN` | workflow | Artifact uploads, issue creation |

**Never expose real keys in logs** — all `logbrain()` calls sanitize sensitive data.

---

## Failure Event Payload Schema

```json
{
  "workflow": "creative-pipeline",
  "job": "generate_storyboard",
  "sha": "abc123...",
  "error": "Storyboard generation crashed after retries",
  "timestamp": "2026-04-01T12:34:56Z",
  "retry_count": 3,
  "circuit_state": "CLOSED",
  "circuit_failures": 2,
  "backoff_total": "7.2s",
  "artifacts": ["creative-failure-logs"]
}
```

---

## Rollback Procedures

### Report666 gh-pages Rollback
```bash
# Automatic on failure
git revert HEAD --no-edit
git push origin gh-pages
```

### Cross-Repo Sync Rollback
If a downstream repo received a bad dispatch:
1. Create issue in target repo
2. Trigger `rollback` event dispatch
3. Target repo reverts to last known good state

---

## Best Practices

1. **Always use circuit_breaker.sh for cross-service calls** (API, dispatches)
2. **Chain retry.sh inside circuit breaker** for transient failures
3. **Set appropriate thresholds** (3 for expensive ops, 5 for critical)
4. **Monitor circuit state files** in `/tmp/brainrot_circuits/`
5. **Upload artifacts on final failure** for post-mortem
6. **Dispatch failure events** for cross-repo awareness

---

*Made with love, jitter, circuits, and deliberate chaos by the Brainrot Collective — empire survives 404s, 5xx, Blender crashes, and cascading doom alike*
