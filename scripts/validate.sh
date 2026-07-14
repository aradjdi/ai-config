#!/bin/bash
# validate.sh - Validate AI configuration files

set -e

AI_DIR="${HOME}/.ai"
ERRORS=0

echo "🔍 Validating AI configuration..."
echo ""

# Check if AI_DIR exists
if [ ! -d "$AI_DIR" ]; then
  echo "❌ AI directory not found: $AI_DIR"
  echo "   Run scripts/setup.sh first"
  exit 1
fi

# Required files
REQUIRED_FILES=(
  "BOOTSTRAP.md"
  "TOOLS.md"
  "identity/profile.md"
  "identity/career.md"
  "identity/preferences.md"
  "principles/engineering.md"
  "principles/architecture.md"
  "principles/frontend.md"
  "principles/backend.md"
  "principles/testing.md"
  "principles/performance.md"
  "principles/communication.md"
)

echo "📄 Checking required files..."
for file in "${REQUIRED_FILES[@]}"; do
  if [ -f "$AI_DIR/$file" ]; then
    echo "  ✅ $file"
  else
    echo "  ❌ Missing: $file"
    ERRORS=$((ERRORS + 1))
  fi
done
echo ""

# Check agents directory
echo "🤖 Checking agents..."
AGENT_DIR="$AI_DIR/agents"
if [ -d "$AGENT_DIR" ]; then
  AGENT_COUNT=$(find "$AGENT_DIR" -name "*.md" -type f | wc -l | tr -d ' ')
  echo "  ✅ Found $AGENT_COUNT agent definitions"
  
  # List agents
  for agent in "$AGENT_DIR"/*.md; do
    if [ -f "$agent" ]; then
      echo "     • $(basename "$agent" .md)"
    fi
  done
else
  echo "  ❌ Agents directory not found"
  ERRORS=$((ERRORS + 1))
fi
echo ""

# Check prompts directory
echo "📝 Checking prompts..."
PROMPT_DIR="$AI_DIR/prompts"
if [ -d "$PROMPT_DIR" ]; then
  PROMPT_COUNT=$(find "$PROMPT_DIR" -name "*.md" -type f | wc -l | tr -d ' ')
  echo "  ✅ Found $PROMPT_COUNT prompt templates"
else
  echo "  ⚠️  Prompts directory not found (optional)"
fi
echo ""

# Check knowledge directory
echo "📚 Checking knowledge base..."
KNOWLEDGE_DIR="$AI_DIR/knowledge"
if [ -d "$KNOWLEDGE_DIR" ]; then
  KNOWLEDGE_COUNT=$(find "$KNOWLEDGE_DIR" -name "*.md" -type f | wc -l | tr -d ' ')
  echo "  ✅ Found $KNOWLEDGE_COUNT knowledge files"
else
  echo "  ⚠️  Knowledge directory not found (optional)"
fi
echo ""

# Check templates directory
echo "📋 Checking templates..."
TEMPLATE_DIR="$AI_DIR/templates"
if [ -d "$TEMPLATE_DIR" ]; then
  TEMPLATE_COUNT=$(find "$TEMPLATE_DIR" -name "*.md" -type f | wc -l | tr -d ' ')
  echo "  ✅ Found $TEMPLATE_COUNT templates"
else
  echo "  ⚠️  Templates directory not found (optional)"
fi
echo ""

# Check for broken internal links
echo "🔗 Checking internal links..."
BROKEN_LINKS=0

for md_file in $(find "$AI_DIR" -name "*.md" -type f); do
  # Extract markdown links [text](path)
  while IFS= read -r link; do
    # Skip external links (http/https)
    if [[ "$link" =~ ^https?:// ]]; then
      continue
    fi
    
    # Skip anchors
    if [[ "$link" =~ ^# ]]; then
      continue
    fi
    
    # Resolve relative path
    FILE_DIR=$(dirname "$md_file")
    TARGET_PATH=$(cd "$FILE_DIR" && realpath -m "$link" 2>/dev/null || echo "")
    
    # Check if target exists
    if [ -n "$TARGET_PATH" ] && [ ! -f "$TARGET_PATH" ]; then
      echo "  ❌ Broken link in $(basename "$md_file"): $link"
      BROKEN_LINKS=$((BROKEN_LINKS + 1))
    fi
  done < <(grep -oP '\]\(\K[^)]+' "$md_file" 2>/dev/null || true)
done

if [ $BROKEN_LINKS -eq 0 ]; then
  echo "  ✅ No broken internal links found"
else
  echo "  ⚠️  Found $BROKEN_LINKS broken link(s)"
fi
echo ""

# Summary
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ $ERRORS -eq 0 ]; then
  echo "✅ Validation passed!"
  echo ""
  echo "Your AI configuration is ready to use."
  echo "See BOOTSTRAP.md for usage instructions."
  exit 0
else
  echo "❌ Validation failed with $ERRORS error(s)"
  echo ""
  echo "Fix the errors above and run validation again."
  exit 1
fi
