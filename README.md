# 🧠 brainrot-scripts_workflow

**Central orchestration hub** for the entire Brainrot ecosystem.  
Automates scripts, GitHub Actions, cross-department pipelines (creative_scripts → storyboards → graphics → vfx → report666).  
One repo to rule them all. Tesla-mad-scientist edition. ⚡

## Directory Structure

```bash
brainrot-scripts_workflow/
├── .github/
│   └── workflows/                  # ← GitHub Actions (your workflow core)
│       ├── creative-pipeline.yml   # triggers creative_scripts + storyboards
│       ├── vfx-orchestrator.yml    # links to brainrot-vfx Python tools
│       ├── report666-deploy.yml    # pushes to brainrotreport666
│       └── ci-lint-all.yml         # universal lint/test across depts
├── scripts/
│   ├── common/                     # shared utils (shell + python)
│   │   ├── utils.sh
│   │   ├── brainrot_env.py
│   │   └── logbrain.sh
│   ├── creative/                   # hooks into brainrot-departments_creative_*
│   │   ├── generate_storyboard.sh
│   │   └── sync_graphics.py
│   ├── vfx/                        # bridges to brainrot-vfx
│   │   ├── render_pipeline.py
│   │   └── effect_chain.sh
│   └── reports/                    # brainrotreport666 glue
│       └── daily_brainrot.sh
├── docs/
│   ├── pipeline-diagram.md
│   └── api.md
├── tests/                          # self-test your workflows
│   └── test_workflow.sh
├── .env.example
├── LICENSE
├── README.md                       # ← you are here
└── CONTRIBUTING.md
```

## Quick Start

```bash
git clone https://github.com/bRaiNRoTRePoRt666X/brainrot-scripts_workflow.git
cd brainrot-scripts_workflow
cp .env.example .env
# → edit .env with your dept tokens
git checkout -b main
git add .
git commit -m "chore: initialize brainrot-scripts_workflow with dir structure + README"
git push -u origin main
```

## How It Connects to the Empire
- **brainrot-departments_creative_scripts** → scripts/creative/
- **brainrot-vfx** → scripts/vfx/ + workflows/vfx-orchestrator.yml
- **brainrotreport666** → scripts/reports/ + deploy workflow
- All other brainrot-* repos get triggered via GitHub secrets + workflow_dispatch.

*chirp chirp* — Scalable. Reusable. Zero duplication. BWOOP.

Ready to ship. Push this and watch the brainrot empire grow. 🚀
