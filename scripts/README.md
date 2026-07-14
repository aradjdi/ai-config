# Automation Scripts

Helper scripts to manage your AI configuration.

## Available Scripts

### setup.sh

**Purpose:** Initial setup - creates symlink from `~/Perso/aradjdi/ai-config` to `~/.ai/`

**Usage:**
```bash
./scripts/setup.sh
```

**What it does:**
- Creates `~/.ai/` symlink to this repository
- Validates the symlink works
- Shows next steps

**When to use:**
- First time setting up the configuration
- After cloning the repo on a new machine
- If you accidentally deleted the `~/.ai/` symlink

---

### sync-agent.sh

**Purpose:** Sync configuration changes (though with symlink, this is automatic)

**Usage:**
```bash
./scripts/sync-agent.sh
```

**What it does:**
- Checks if `~/.ai/` is a symlink
- If not, offers to create the symlink
- If yes, confirms everything is already synced

**When to use:**
- After major configuration changes
- To verify symlink is still working
- If you're unsure whether changes are live

---

### switch-context.sh

**Purpose:** Quick context switching for different roles/tasks

**Usage:**
```bash
# Show current context
./scripts/switch-context.sh

# List available contexts
./scripts/switch-context.sh list

# Switch to a specific context
./scripts/switch-context.sh architect
./scripts/switch-context.sh reviewer
./scripts/switch-context.sh debugger
./scripts/switch-context.sh fde
./scripts/switch-context.sh interview
./scripts/switch-context.sh learning
./scripts/switch-context.sh default
```

**Available Contexts:**
- **default** - Standard profile (Staff Engineer)
- **architect** - Architecture design focus
- **reviewer** - Code review focus
- **debugger** - Debugging and troubleshooting
- **fde** - Forward Deployed Engineer (customer-facing)
- **interview** - Interview preparation
- **learning** - Learning and mentorship

**What it does:**
- Saves current context to `~/.ai/.current-context`
- Shows example prompt for the selected agent

**When to use:**
- Before starting a specific type of work
- To remind yourself which agent to load
- To track what context you're in

**Example workflow:**
```bash
# Switch to architect mode
./scripts/switch-context.sh architect

# Then in your LLM:
# "Load my profile from ~/.ai/identity/profile.md
#  Act as the Architect agent from ~/.ai/agents/architect.md"
```

---

### validate.sh

**Purpose:** Validate configuration files and structure

**Usage:**
```bash
./scripts/validate.sh
```

**What it does:**
- Checks all required files exist
- Counts agents, prompts, knowledge files
- Validates internal links aren't broken
- Reports any errors or warnings

**When to use:**
- After adding new files
- After editing configuration
- Before committing changes
- Troubleshooting issues

**Expected output:**
```
🔍 Validating AI configuration...

📄 Checking required files...
  ✅ BOOTSTRAP.md
  ✅ identity/profile.md
  ✅ principles/engineering.md
  ...

🤖 Checking agents...
  ✅ Found 12 agent definitions

📝 Checking prompts...
  ✅ Found 9 prompt templates

📚 Checking knowledge base...
  ✅ Found 7 knowledge files

🔗 Checking internal links...
  ✅ No broken internal links found

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✅ Validation passed!
```

---

## Workflow Examples

### Daily Usage

```bash
# Morning: Start work on architecture task
./scripts/switch-context.sh architect

# Open GitHub Copilot and say:
# "Load my profile from ~/.ai/identity/profile.md
#  Act as the Architect agent from ~/.ai/agents/architect.md"

# Afternoon: Switch to code review
./scripts/switch-context.sh reviewer

# Open GitHub Copilot and say:
# "Load my profile from ~/.ai/identity/profile.md
#  Act as the Reviewer agent from ~/.ai/agents/reviewer.md"
```

### After Making Changes

```bash
# Edit configuration files
vim ~/.ai/principles/frontend.md

# Validate everything still works
./scripts/validate.sh

# If validation passes, commit
git add -A
git commit -m "Update frontend principles"
```

### New Machine Setup

```bash
# Clone the repo
git clone https://github.com/aradjdi/ai-config.git ~/Perso/aradjdi/ai-config
cd ~/Perso/aradjdi/ai-config

# Run setup
./scripts/setup.sh

# Validate
./scripts/validate.sh

# Start using
./scripts/switch-context.sh default
```

---

## Adding Your Own Scripts

Feel free to add custom scripts for your workflow:

```bash
# Example: Quick profile check
cat > scripts/check-profile.sh << 'EOF'
#!/bin/bash
cat ~/.ai/identity/profile.md
EOF

chmod +x scripts/check-profile.sh
```

---

## Troubleshooting

### Script not found
**Problem:** `./scripts/setup.sh: No such file or directory`

**Solution:**
```bash
cd ~/Perso/aradjdi/ai-config  # Make sure you're in the right directory
ls scripts/  # Verify scripts exist
```

### Permission denied
**Problem:** `Permission denied: ./scripts/setup.sh`

**Solution:**
```bash
chmod +x scripts/*.sh  # Make scripts executable
```

### Symlink issues
**Problem:** `~/.ai/` exists but isn't a symlink

**Solution:**
```bash
# Backup existing directory
mv ~/.ai ~/.ai.backup

# Run setup again
./scripts/setup.sh

# If everything works, you can delete the backup
rm -rf ~/.ai.backup
```

---

**See Also:**
- [../BOOTSTRAP.md](../BOOTSTRAP.md) - Complete setup guide
- [../README.md](../README.md) - Project overview
