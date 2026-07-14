#!/bin/bash
# sync-agent.sh - Sync agent configuration changes

set -e

SOURCE_DIR="${HOME}/Perso/aradjdi/ai-config"
TARGET_DIR="${HOME}/.ai"

echo "🔄 Syncing AI configuration..."

# Check if source exists
if [ ! -d "$SOURCE_DIR" ]; then
  echo "❌ Source directory not found: $SOURCE_DIR"
  exit 1
fi

# Check if target is a symlink
if [ -L "$TARGET_DIR" ]; then
  echo "✅ Target is already a symlink. Nothing to sync."
  echo "   (Changes in $SOURCE_DIR are automatically reflected)"
  exit 0
fi

# If target is a real directory, warn user
if [ -d "$TARGET_DIR" ]; then
  echo "⚠️  Target directory exists but is not a symlink."
  echo "   Consider removing it and re-running setup.sh"
  exit 1
fi

# If target doesn't exist, create symlink
echo "📁 Creating symlink: $TARGET_DIR -> $SOURCE_DIR"
ln -s "$SOURCE_DIR" "$TARGET_DIR"

echo "✅ Configuration synced!"
