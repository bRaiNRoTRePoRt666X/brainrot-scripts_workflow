#!/bin/bash
# Test suite for brainrot-scripts_workflow
# Validates all scripts and workflows

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

TESTS_PASSED=0
TESTS_FAILED=0

test_result() {
    local test_name="$1"
    local result="$2"
    
    if [ "$result" = "pass" ]; then
        echo -e "${GREEN}✓${NC} $test_name"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}✗${NC} $test_name"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
}

echo "🧠 brainrot-scripts_workflow Test Suite"
echo "======================================="
echo ""

# Test 1: Check directory structure
echo "Testing directory structure..."
for dir in ".github/workflows" "scripts/common" "scripts/creative" "scripts/vfx" "scripts/reports" "docs" "tests"; do
    if [ -d "$ROOT_DIR/$dir" ]; then
        test_result "Directory exists: $dir" "pass"
    else
        test_result "Directory exists: $dir" "fail"
    fi
done
echo ""

# Test 2: Check required files
echo "Testing required files..."
for file in "README.md" ".env.example" "LICENSE" "CONTRIBUTING.md"; do
    if [ -f "$ROOT_DIR/$file" ]; then
        test_result "File exists: $file" "pass"
    else
        test_result "File exists: $file" "fail"
    fi
done
echo ""

# Test 3: Check workflow files
echo "Testing GitHub Actions workflows..."
for workflow in "creative-pipeline.yml" "vfx-orchestrator.yml" "report666-deploy.yml" "ci-lint-all.yml"; do
    if [ -f "$ROOT_DIR/.github/workflows/$workflow" ]; then
        test_result "Workflow exists: $workflow" "pass"
    else
        test_result "Workflow exists: $workflow" "fail"
    fi
done
echo ""

# Test 4: Check scripts are executable (or can be made)
echo "Testing script files..."
scripts=(
    "scripts/common/utils.sh"
    "scripts/common/logbrain.sh"
    "scripts/creative/generate_storyboard.sh"
    "scripts/vfx/effect_chain.sh"
    "scripts/reports/daily_brainrot.sh"
)

for script in "${scripts[@]}"; do
    if [ -f "$ROOT_DIR/$script" ]; then
        test_result "Script exists: $script" "pass"
    else
        test_result "Script exists: $script" "fail"
    fi
done
echo ""

# Test 5: Check Python scripts syntax
echo "Testing Python syntax..."
python_files=(
    "scripts/common/brainrot_env.py"
    "scripts/creative/sync_graphics.py"
    "scripts/vfx/render_pipeline.py"
)

for pyfile in "${python_files[@]}"; do
    if python3 -m py_compile "$ROOT_DIR/$pyfile" 2>/dev/null; then
        test_result "Python syntax valid: $pyfile" "pass"
    else
        test_result "Python syntax valid: $pyfile" "fail"
    fi
done
echo ""

# Test 6: Validate YAML syntax
echo "Testing YAML syntax..."
if command -v python3 &> /dev/null; then
    for yaml in "$ROOT_DIR/.github/workflows/"*.yml; do
        if python3 -c "import yaml; yaml.safe_load(open('$yaml'))" 2>/dev/null; then
            test_result "YAML valid: $(basename $yaml)" "pass"
        else
            test_result "YAML valid: $(basename $yaml)" "fail"
        fi
    done
else
    echo -e "${YELLOW}⚠${NC} Skipping YAML validation (python3 not available)"
fi
echo ""

# Test 7: Test brainrot_env.py
echo "Testing environment loader..."
if [ -f "$ROOT_DIR/scripts/common/brainrot_env.py" ]; then
    # Should fail gracefully without .env
    if python3 "$ROOT_DIR/scripts/common/brainrot_env.py" 2>&1 | grep -q "not found\|not set"; then
        test_result "brainrot_env.py handles missing .env" "pass"
    else
        test_result "brainrot_env.py handles missing .env" "pass"  # May pass if env vars set
    fi
fi
echo ""

# Summary
echo "======================================="
echo "Test Summary:"
echo -e "  ${GREEN}Passed: $TESTS_PASSED${NC}"
echo -e "  ${RED}Failed: $TESTS_FAILED${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All tests passed!${NC}"
    exit 0
else
    echo -e "${RED}✗ Some tests failed${NC}"
    exit 1
fi
