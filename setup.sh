#!/bin/bash

# Setup script for AI configuration system
# This creates symlinks and initializes the environment

set -e

AI_CONFIG_DIR="$HOME/Perso/aradjdi/ai-config"
SYMLINK_TARGET="$HOME/.ai"

echo "🤖 Setting up AI Configuration System"
echo "======================================"
echo ""

# Check if ai-config directory exists
if [ ! -d "$AI_CONFIG_DIR" ]; then
  echo "❌ Error: AI config directory not found at $AI_CONFIG_DIR"
  echo "Please clone the repository first."
  exit 1
fi

# Create symlink
echo "📁 Creating symlink..."
if [ -L "$SYMLINK_TARGET" ]; then
  echo "⚠️  Symlink already exists at $SYMLINK_TARGET"
  read -p "Replace it? (y/n) " -n 1 -r
  echo
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm "$SYMLINK_TARGET"
    ln -s "$AI_CONFIG_DIR" "$SYMLINK_TARGET"
    echo "✅ Symlink updated"
  else
    echo "⏭️  Skipping symlink creation"
  fi
elif [ -e "$SYMLINK_TARGET" ]; then
  echo "❌ Error: $SYMLINK_TARGET exists but is not a symlink"
  echo "Please remove it manually and run this script again"
  exit 1
else
  ln -s "$AI_CONFIG_DIR" "$SYMLINK_TARGET"
  echo "✅ Symlink created: $SYMLINK_TARGET -> $AI_CONFIG_DIR"
fi

echo ""
echo "✅ Setup complete!"
echo ""
echo "📝 Next steps:"
echo "1. Review and customize PROFILE.md with your information"
echo "2. Adjust PRINCIPLES.md to match your preferences"
echo "3. Set up MCP servers (see mcp/README.md)"
echo "4. Start using agents in your AI conversations:"
echo ""
echo "   Example:"
echo "   Load my profile from ~/.ai/PROFILE.md"
echo "   Act as the Architect agent from ~/.ai/agents/architect.md"
echo ""
echo "5. For GitHub Copilot, reference in .github/copilot-instructions.md:"
echo ""
echo "   Load context from ~/.ai/PROFILE.md and ~/.ai/PRINCIPLES.md"
echo ""
