#!/bin/bash

# orchestrator.sh - Automates task claiming, implementation, review, testing, and committing
# Usage: ./orchestrator.sh

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Multiverse Book Club - Task Orchestrator     ║${NC}"
echo -e "${BLUE}╔════════════════════════════════════════════════╗${NC}"
echo ""

# Check if claude command exists
if ! command -v claude &> /dev/null; then
    echo -e "${RED}Error: claude command not found. Please install Claude Code CLI.${NC}"
    exit 1
fi

# Step 1: IMPLEMENTATION PHASE
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}PHASE 1: CLAIM & IMPLEMENT${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${YELLOW}Looking at roadmap to find next task...${NC}"
echo ""

IMPLEMENT_PROMPT="Look at ROADMAP.md and find the next uncompleted task (one that doesn't have ✅).

Choose the first incomplete task you find, following the group order (A, B, C, etc.).

Then:
1. Mark it as in progress by adding '🔨 IN PROGRESS' after the task title in the roadmap
2. Read the OPENSPEC.md to understand the requirements
3. Implement the task completely according to the spec
4. Make sure all subtasks are completed
5. Update the roadmap marking all subtasks with ✅ when done

Important:
- Only work on ONE task at a time
- Follow the spec exactly
- Build/compile to verify it works
- Do NOT commit anything (that comes in phase 3)

When you're done, output: 'IMPLEMENTATION COMPLETE: [Task Name]'"

claude --dangerously-skip-permissions --print-prompts "$IMPLEMENT_PROMPT"

if [ $? -ne 0 ]; then
    echo -e "${RED}Implementation phase failed!${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}✓ Implementation phase complete${NC}"
echo ""

# Step 2: REVIEW & TEST PHASE
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}PHASE 2: REVIEW & TEST${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${YELLOW}Reviewing code and writing tests...${NC}"
echo ""

REVIEW_PROMPT="Look at the git diff to see what was just implemented.

Your tasks:
1. Review the code for:
   - Correctness and adherence to the spec
   - Code quality and Swift best practices
   - Potential bugs or issues
   - Missing error handling
2. Fix any issues you find
3. Write unit tests for the new functionality (if not already written)
4. Run the tests to make sure they pass
5. Build the project to ensure no compilation errors

Important:
- Fix all issues before proceeding
- Tests should be comprehensive
- Do NOT commit anything (that comes in phase 3)

When you're done, output: 'REVIEW COMPLETE: All tests passing'"

claude --dangerously-skip-permissions --print-prompts "$REVIEW_PROMPT"

if [ $? -ne 0 ]; then
    echo -e "${RED}Review phase failed!${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}✓ Review and test phase complete${NC}"
echo ""

# Step 3: COMMIT & DOCUMENT PHASE
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}PHASE 3: COMMIT & DOCUMENT${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${YELLOW}Creating commit and updating docs...${NC}"
echo ""

COMMIT_PROMPT="Look at the git status and git diff to see all changes.

Your tasks:
1. Update ROADMAP.md:
   - Remove the '🔨 IN PROGRESS' marker
   - Add ✅ to the main task title
   - Add a status section with completion date and file references
2. Create a comprehensive git commit:
   - Stage all relevant files
   - Write a clear, descriptive commit message
   - Format: '[Task ID]: Brief description\n\nDetailed changes:\n- Change 1\n- Change 2\n\nCo-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>'
3. Push to GitHub (main branch)

When you're done, output: 'COMMIT COMPLETE: [commit hash]'"

claude --dangerously-skip-permissions --print-prompts "$COMMIT_PROMPT"

if [ $? -ne 0 ]; then
    echo -e "${RED}Commit phase failed!${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}✓ Commit and documentation phase complete${NC}"
echo ""

# Summary
echo -e "${BLUE}╔════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║           ORCHESTRATION COMPLETE! 🎉           ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}All phases completed successfully:${NC}"
echo -e "  ✓ Task claimed and implemented"
echo -e "  ✓ Code reviewed and tested"
echo -e "  ✓ Changes committed and pushed"
echo ""
echo -e "${YELLOW}Check the git log for the commit details.${NC}"
echo ""
