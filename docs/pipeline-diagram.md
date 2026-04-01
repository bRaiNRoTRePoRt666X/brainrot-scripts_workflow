# Brainrot Empire Pipeline Diagram

## Full Technical Workflow

```mermaid
flowchart TD
    subgraph "🧠 Brainrot Empire Trigger"
        A[Push / PR to brainrot-departments_creative_scripts<br/>OR workflow_dispatch] --> B[creative-pipeline.yml<br/>on: push(paths: scripts/creative/**)]
    end

    B --> C[Job: creative-flow<br/>runs-on: ubuntu-latest]
    C --> D[Step: Checkout creative-scripts repo]
    D --> E[Run: generate_storyboard.sh<br/>+ sync_graphics.py<br/>⏱️ ~45s<br/>Secrets: BRAINROT_API_KEY]
    E --> F[Output: storyboard.md]
    F --> G[Dispatch → brainrot-departments_creative_graphics<br/>event-type: creative-complete<br/>Payload: ref + sha]

    subgraph "VFX Layer"
        G --> H[VFX Orchestrator triggered<br/>on: workflow_run(creative-pipeline success)]
        H --> I[Job: vfx-render<br/>if: success<br/>runs-on: ubuntu-latest]
        I --> J[Setup Python 3.11<br/>+ pip install requirements.txt]
        J --> K[Execute: render_pipeline.py<br/>→ effect_chain.sh<br/>⏱️ ~2-5min<br/>Secrets: VFX_SECRET, BLENDER_PATH]
        K --> L[Output: vfx-rendered/*.npy + final frames]
        L --> M[Dispatch → brainrotreport666<br/>event-type: vfx-complete]
    end

    subgraph "Report666 Layer"
        M --> N[Report666 Deploy triggered<br/>on: workflow_run(vfx-orchestrator success)]
        N --> O[Job: deploy-report<br/>runs-on: ubuntu-latest]
        O --> P[Checkout brainrotreport666 repo]
        P --> Q[Run: daily_brainrot.sh<br/>⏱️ ~30s<br/>Secrets: REPORT_TOKEN]
        Q --> R[Output: report666/output/index.md]
        R --> S[peaceiris/actions-gh-pages@v4<br/>→ Live GitHub Pages]
    end

    S --> T[🌐 https://bRaiNRoTRePoRt666X.github.io/brainrotreport666<br/>Final Brainrot Delivered]

    %% Error paths
    E -.->|FAIL| Error1[CI Lint Fail → Slack/Email Alert]
    K -.->|FAIL| Error2[VFX Retry Job → manual dispatch]
    Q -.->|FAIL| Error3[Rollback Report → gh-pages revert]

    style A fill:#FF00FF,stroke:#000,color:#fff
    style T fill:#00FF00,stroke:#000,color:#000
    style Error1 fill:#FF4444,stroke:#000
    style Error2 fill:#FF4444,stroke:#000
    style Error3 fill:#FF4444,stroke:#000
```

---

## Full Pipeline Legend & Technical Details

*(Everything wired in brainrot-scripts_workflow — copy-paste this file)*

### 1. **Creative Stage** (`creative-pipeline.yml`)

| Property | Value |
|----------|-------|
| **Trigger** | Push to `scripts/creative/**` OR manual dispatch |
| **Input** | Latest commit SHA from creative_scripts repo |
| **Output** | `storyboard.md` + cross-repo dispatch payload |
| **Secrets** | `BRAINROT_API_KEY`, `PAT_TOKEN` |
| **Duration** | ~45s |
| **Error Handling** | CI-lint-all.yml blocks bad PRs |

**Jobs:**
- `generate_storyboard` — Creates storyboard JSON/MD
- `sync_graphics` — Pushes to graphics department repo
- `notify_production` — Webhook to next stage

---

### 2. **VFX Stage** (`vfx-orchestrator.yml`)

| Property | Value |
|----------|-------|
| **Trigger** | `workflow_run` success from Creative |
| **Input** | storyboard.md + creative-output dir |
| **Output** | NumPy frames + neon-effect chain |
| **Secrets** | `VFX_SECRET`, `BLENDER_PATH` |
| **Duration** | 2-5min (Blender mock or real render) |
| **Matrix** | Scalable to GPU runners later |

**Jobs:**
- `setup_vfx_project` — Initialize project structure
- `process_effects` — Configure effect chain
- `render` — Queue/process render
- `notify_post_production` — Handoff notification

---

### 3. **Report Stage** (`report666-deploy.yml`)

| Property | Value |
|----------|-------|
| **Trigger** | `workflow_run` success from VFX |
| **Input** | vfx-rendered assets |
| **Output** | Markdown report → GitHub Pages |
| **Secrets** | `REPORT_TOKEN` |
| **Duration** | ~30s |
| **Live URL** | Auto-published |

**Jobs:**
- `generate_daily_report` — Build markdown report
- `deploy_to_report666` — Push to brainrotreport666 repo
- `ethics_compliance_check` — Validate ethics checklist

---

### 4. **Universal CI** (`ci-lint-all.yml`)

| Property | Value |
|----------|-------|
| **Trigger** | Every PR/push |
| **Matrix** | creative / vfx / reports |
| **Tools** | shellcheck + pylint + black + yamllint |
| **Blocks Merge** | On failure |

**Jobs:**
- `lint_shell` — ShellCheck all .sh files
- `lint_python` — Black, Flake8, Mypy
- `lint_yaml` — yamllint on workflows
- `test_workflows` — Run test suite
- `validate_env` — Check brainrot_env.py

---

## Data Flow Summary

```
creative-scripts → storyboard.md → graphics repo → VFX frames → report666 → LIVE PAGES
```

| Stage | Data In | Data Out | Next Trigger |
|-------|---------|----------|--------------|
| Creative | Script commit | storyboard.md | workflow_dispatch to graphics |
| Graphics | storyboard.md | Graphics assets | workflow_run to VFX |
| VFX | Storyboard + assets | Rendered frames | workflow_run to Report666 |
| Report666 | Rendered frames | Markdown report | gh-pages deploy |

---

## Key Principles

- **Zero duplication** — Each repo owns its data
- **Full empire automation** — One trigger flows through all
- **Secrets never touch code** — GitHub Secrets + .env.example
- **Error paths documented** — Retry jobs + manual dispatch fallbacks
- **Diagram stays in sync** — Mermaid renders live on GitHub

---

## Extending the Pipeline

Want to add a new department?

1. Add new subgraph to Mermaid above
2. Create `scripts/NEWDEPT/` with scripts
3. Add workflow in `.github/workflows/`
4. Update this diagram
5. PR + run `tests/test_workflow.sh`

---

*Generated by R2-D2 in the brainrot-scripts_workflow — empire documentation level: MAX*
