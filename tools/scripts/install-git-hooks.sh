#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}📦 Installing Git hooks for Conventional Commits...${NC}"

# Get the root of the git repository
GIT_ROOT=$(git rev-parse --show-toplevel 2>/dev/null)

if [ -z "$GIT_ROOT" ]; then
  echo -e "${RED}❌ Not a git repository${NC}"
  exit 1
fi

# Create .git/hooks directory if it doesn't exist
mkdir -p "$GIT_ROOT/.git/hooks"

# Copy commit-msg hook
if [ -f "$GIT_ROOT/.git-hooks/commit-msg" ]; then
  cp "$GIT_ROOT/.git-hooks/commit-msg" "$GIT_ROOT/.git/hooks/commit-msg"
  chmod +x "$GIT_ROOT/.git/hooks/commit-msg"
  echo -e "${GREEN}✅ commit-msg hook installed${NC}"
else
  echo -e "${YELLOW}⚠️ No commit-msg hook found in .git-hooks/${NC}"
fi

# Copy pre-commit hook if it exists
if [ -f "$GIT_ROOT/.git-hooks/pre-commit" ]; then
  cp "$GIT_ROOT/.git-hooks/pre-commit" "$GIT_ROOT/.git/hooks/pre-commit"
  chmod +x "$GIT_ROOT/.git/hooks/pre-commit"
  echo -e "${GREEN}✅ pre-commit hook installed${NC}"
fi

echo -e "${GREEN}✅ Git hooks installation complete!${NC}"
