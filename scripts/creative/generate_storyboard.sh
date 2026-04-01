#!/bin/bash
# Generates a fresh storyboard MD from creative_scripts repo
# Called by creative-pipeline.yml

source "$(dirname "$0")/../common/utils.sh"
check_env

logbrain "Generating storyboard for commit $GITHUB_SHA"

cat > storyboard.md << EOF
# 🧠 Brainrot Storyboard — $(date '+%Y-%m-%d')

## Scene 1: Chaos Intro
- Visual: Neon brain exploding
- Audio: BWEEP BWEEP!
- Duration: 3s

## Scene 2: Empire Build
- Visual: Pipelines connecting repos
- Audio: *whirrrrrr*
- Duration: 5s

## Scene 3: VFX Drop
- Visual: Rendered madness
- Audio: WEE-OOO!
- Duration: 4s

**Total runtime:** 12s. Ready for graphics sync.
EOF

logbrain "Storyboard generated → storyboard.md"
mkdir -p ../../creative-scripts/output/ 2>/dev/null || true
cp storyboard.md ../../creative-scripts/output/ 2>/dev/null || true
