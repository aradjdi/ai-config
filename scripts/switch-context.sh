#!/bin/bash
# switch-context.sh - Quick context switching for different projects/roles

set -e

AI_DIR="${HOME}/.ai"

# Available contexts
CONTEXTS=(
  "default:Default profile (Staff Engineer at Contentsquare)"
  "architect:Architecture design focus"
  "reviewer:Code review focus"
  "debugger:Debugging and troubleshooting"
  "fde:Forward Deployed Engineer (customer-facing)"
  "interview:Interview preparation"
  "learning:Learning and mentorship"
)

# Show current context
show_current() {
  if [ -f "$AI_DIR/.current-context" ]; then
    CURRENT=$(cat "$AI_DIR/.current-context")
    echo "📍 Current context: $CURRENT"
  else
    echo "📍 Current context: default"
  fi
}

# List available contexts
list_contexts() {
  echo ""
  echo "Available contexts:"
  echo ""
  for context in "${CONTEXTS[@]}"; do
    IFS=: read -r name desc <<< "$context"
    echo "  • $name - $desc"
  done
  echo ""
}

# Switch context
switch_to() {
  CONTEXT=$1
  
  # Validate context
  VALID=false
  for ctx in "${CONTEXTS[@]}"; do
    IFS=: read -r name desc <<< "$ctx"
    if [ "$name" = "$CONTEXT" ]; then
      VALID=true
      break
    fi
  done
  
  if [ "$VALID" = false ]; then
    echo "❌ Invalid context: $CONTEXT"
    list_contexts
    exit 1
  fi
  
  # Save current context
  echo "$CONTEXT" > "$AI_DIR/.current-context"
  echo "✅ Switched to context: $CONTEXT"
  echo ""
  
  # Show example prompt
  case $CONTEXT in
    architect)
      echo "💡 Example prompt:"
      echo "   Load my profile from ~/.ai/identity/profile.md"
      echo "   Act as the Architect agent from ~/.ai/agents/architect.md"
      ;;
    reviewer)
      echo "💡 Example prompt:"
      echo "   Load my profile from ~/.ai/identity/profile.md"
      echo "   Act as the Reviewer agent from ~/.ai/agents/reviewer.md"
      ;;
    debugger)
      echo "💡 Example prompt:"
      echo "   Load my profile from ~/.ai/identity/profile.md"
      echo "   Act as the Debugger agent from ~/.ai/agents/debugger.md"
      ;;
    fde)
      echo "💡 Example prompt:"
      echo "   Load my profile from ~/.ai/identity/profile.md"
      echo "   Act as the FDE agent from ~/.ai/agents/fde.md"
      ;;
    interview)
      echo "💡 Example prompt:"
      echo "   Load my profile from ~/.ai/identity/profile.md"
      echo "   Act as the Interviewer agent from ~/.ai/agents/interviewer.md"
      ;;
    learning)
      echo "💡 Example prompt:"
      echo "   Load my profile from ~/.ai/identity/profile.md"
      echo "   Act as the Mentor agent from ~/.ai/agents/mentor.md"
      ;;
    default)
      echo "💡 Example prompt:"
      echo "   Load my profile from ~/.ai/identity/profile.md"
      echo "   Use principles from ~/.ai/principles/"
      ;;
  esac
}

# Main
case "${1:-}" in
  ""|current)
    show_current
    ;;
  list)
    show_current
    list_contexts
    ;;
  *)
    switch_to "$1"
    ;;
esac
