#!/bin/bash
# Chains post-render effects — called by render_pipeline or workflow

source "$(dirname "$0")/../common/utils.sh"
check_env

logbrain "Applying effect chain to VFX output"

# Example chain: compress + add watermark
for file in vfx-rendered/*; do
  if [[ $file == *.npy ]]; then
    logbrain "Effect: neon glow on $file"
    # Real effect would use opencv but mock for now
    cp "$file" "vfx-rendered/final_$(basename "$file")"
  fi
done

logbrain "Effect chain complete — ready for report dispatch"
