# 🧠 How to Contribute to brainrot-scripts_workflow

**Brainrot Empire Code of Chaos** — We move fast, break nothing important, ship daily.

## 1. Branching
- `feature/NAME` for new scripts/workflows
- `fix/NAME` for hotfixes
- `chore/NAME` for docs/requirements
- Always PR against `main`

## 2. Commit Style (conventional + brainrot flavor)
```
feat(creative): add storyboard generator
fix(vfx): handle blender crash on render
docs: update pipeline diagram
chore: bump numpy in requirements.txt
```

## 3. Adding a New Dept Script
1. Put shell in `scripts/DEPT/`
2. Add Python in `scripts/DEPT/`
3. Wire into `.github/workflows/creative-pipeline.yml` (or new one)
4. Update `docs/pipeline-diagram.md`
5. Run `bash tests/test_workflow.sh` locally

## 4. Secrets You'll Need (never commit)
- `BRAINROT_API_KEY`
- `PAT_TOKEN` (for cross-repo dispatch)
- `VFX_SECRET` / `BLENDER_PATH`
- `REPORT_TOKEN`

## 5. Testing
```bash
bash tests/test_workflow.sh
# or trigger workflow_dispatch from GitHub UI
```

## 6. Review Rules
- At least 1 approval from another brainrot dev
- All lints must pass (CI does it)
- Diagram updated if pipeline changes

**Questions?** Open an issue with label `brainrot-help`.  
We are legion. We ship. ⚡

*Made with love and too much caffeine by the Brainrot Collective*
