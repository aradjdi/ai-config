# External Tools Guide

This guide covers how to integrate external tools with your AI configuration using the Model Context Protocol (MCP) and other methods.

## Overview

Your AI agents can directly access:
- **GitHub** - Repos, PRs, issues, actions
- **Linear/Jira** - Tasks, projects, sprints
- **Slack** - Messages, channels, threads
- **PostgreSQL** - Database queries
- **Figma** - Designs, prototypes
- **Sentry** - Error tracking
- **Grafana** - Metrics, dashboards
- **Notion** - Documentation, wikis

## Model Context Protocol (MCP)

MCP is the standard way to connect AI agents to external services.

### What is MCP?

**Model Context Protocol** lets AI assistants:
- Read from external sources
- Write to external systems
- Execute commands
- Access real-time data

All without you copying/pasting data.

### MCP Configuration

Your MCP config is in [mcp/config.json](./mcp/config.json).

**Basic structure:**
```json
{
  "mcpServers": {
    "github": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-github"],
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "<your-token>"
      }
    }
  }
}
```

---

## GitHub Integration

### What You Can Do

- Search repos, issues, PRs
- Read file contents
- Create/update issues and PRs
- Run GitHub Actions
- Access commit history

### Setup (MCP)

**1. Install GitHub MCP server:**
```bash
npm install -g @modelcontextprotocol/server-github
```

**2. Create GitHub Personal Access Token:**
- Go to: https://github.com/settings/tokens
- Generate new token (classic)
- Scopes: `repo`, `read:org`, `read:user`

**3. Configure MCP:**

Edit `mcp/config.json`:
```json
{
  "mcpServers": {
    "github": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-github"],
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "ghp_your_token_here"
      }
    }
  }
}
```

**4. Use in conversations:**
```
Show me open PRs in my repo
Search for issues labeled "bug"
Read the contents of src/App.tsx
```

### Alternative: GitHub CLI

**Install:**
```bash
brew install gh
gh auth login
```

**Usage with AI:**
```
Load my profile from ~/.ai/PROFILE.md

Run this command and analyze the output:
gh pr list --state open --json number,title,author
```

**Common commands:**
```bash
# PRs
gh pr list
gh pr view 123
gh pr create
gh pr review

# Issues
gh issue list
gh issue view 456
gh issue create

# Repos
gh repo view
gh repo list

# Workflows
gh run list
gh run view
```

---

## Linear Integration

### What You Can Do

- Search issues
- Update issue status
- Create tasks
- View team projects
- Query sprint data

### Setup (MCP)

**1. Install Linear MCP server:**
```bash
npm install -g @linear/mcp-server
```

**2. Get Linear API Key:**
- Go to: https://linear.app/settings/api
- Create new API key

**3. Configure MCP:**
```json
{
  "mcpServers": {
    "linear": {
      "command": "npx",
      "args": ["-y", "@linear/mcp-server"],
      "env": {
        "LINEAR_API_KEY": "lin_api_your_key_here"
      }
    }
  }
}
```

**4. Use in conversations:**
```
Show me issues assigned to me
Update ENG-123 to "In Progress"
Create a task for the bug we just found
```

---

## Jira Integration

### What You Can Do

- Search issues
- Update tickets
- Create subtasks
- View sprint boards
- Query JQL

### Setup (Manual - No standard MCP yet)

**Use Jira CLI:**

**Install:**
```bash
npm install -g jira-cli
jira config
```

**Usage with AI:**
```
Load my profile from ~/.ai/PROFILE.md

Run this command and help me analyze:
jira ls -a ahmed.radjdi -s "In Progress"
```

**Common commands:**
```bash
# List issues
jira ls

# View issue
jira show PROJ-123

# Create issue
jira new -t Bug -s "Title" -d "Description"

# Update issue
jira assign PROJ-123 ahmed.radjdi
jira transition PROJ-123 "In Progress"

# JQL search
jira ls --jql "project=PROJ AND status='In Progress'"
```

---

## Slack Integration

### What You Can Do

- Read messages
- Send messages
- Search conversations
- Access channel history

### Setup (MCP)

**1. Install Slack MCP server:**
```bash
npm install -g @modelcontextprotocol/server-slack
```

**2. Create Slack App:**
- Go to: https://api.slack.com/apps
- Create new app
- Add scopes: `channels:history`, `channels:read`, `chat:write`, `users:read`
- Install to workspace
- Copy Bot User OAuth Token

**3. Configure MCP:**
```json
{
  "mcpServers": {
    "slack": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-slack"],
      "env": {
        "SLACK_BOT_TOKEN": "xoxb-your-token-here"
      }
    }
  }
}
```

**4. Use in conversations:**
```
What are the latest messages in #engineering?
Send a message to #team channel about the deployment
Search for messages about "authentication bug"
```

---

## Database Access

### PostgreSQL

**What You Can Do:**
- Query tables
- Analyze data
- Generate reports
- Debug data issues

**Setup (MCP):**

**1. Install PostgreSQL MCP server:**
```bash
npm install -g @modelcontextprotocol/server-postgres
```

**2. Configure MCP:**
```json
{
  "mcpServers": {
    "postgres": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-postgres"],
      "env": {
        "POSTGRES_CONNECTION_STRING": "postgresql://user:pass@localhost:5432/dbname"
      }
    }
  }
}
```

**3. Use in conversations:**
```
Query the users table for active accounts
Show me the schema for the orders table
Analyze sales data from the last 30 days
```

**Security note:** Only connect to development databases via MCP. Never expose production credentials.

---

## Figma Integration

### What You Can Do

- Read design files
- Export components
- Get design tokens
- Access prototypes

### Setup (MCP)

**1. Get Figma Access Token:**
- Go to: https://www.figma.com/developers/api#access-tokens
- Generate token

**2. Configure MCP:**
```json
{
  "mcpServers": {
    "figma": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-figma"],
      "env": {
        "FIGMA_ACCESS_TOKEN": "figd_your_token_here"
      }
    }
  }
}
```

**3. Use in conversations:**
```
Show me components in the Design System file
Export the Button component as SVG
What are the color tokens defined?
```

---

## File System Access

### What You Can Do

- Read project files
- Write new files
- Search codebases
- Analyze directory structures

### Setup (Built-in)

Most AI assistants have built-in file system access when working in a project.

**Usage:**
```
Load my profile from ~/.ai/PROFILE.md

Read the file src/components/Button.tsx
List all files in the src/ directory
Search for "API_KEY" in the codebase
```

---

## Git Integration

### What You Can Do

- View commit history
- Compare branches
- Analyze diffs
- Review changes

### Setup (Git CLI)

**Git is usually already installed.**

**Usage with AI:**
```
Load my profile from ~/.ai/PROFILE.md

Run this command and help me understand:
git log --oneline --graph --all
```

**Common commands:**
```bash
# History
git log --oneline
git log --author="Ahmed"
git log --since="2 weeks ago"

# Diffs
git diff main..feature
git diff HEAD~1

# Branches
git branch -a
git branch -vv

# Status
git status
git show HEAD
```

---

## Terminal Integration

### What You Can Do

- Run commands
- Execute scripts
- Analyze output
- Debug issues

### Usage

**All AI assistants with terminal access:**
```
Load my profile from ~/.ai/PROFILE.md

Run: npm test
Analyze the output and tell me what's failing
```

**Common workflows:**
```bash
# Testing
npm test
npm run test:coverage

# Building
npm run build
npm run lint

# Deployment
kubectl get pods
docker ps

# Monitoring
curl -s https://api.example.com/health | jq
tail -f /var/log/app.log
```

---

## API Testing

### cURL + jq

**Query APIs from terminal:**

```bash
# Simple request
curl https://api.example.com/users

# With headers
curl -H "Authorization: Bearer token" https://api.example.com/users

# POST request
curl -X POST https://api.example.com/users \
  -H "Content-Type: application/json" \
  -d '{"name": "Ahmed"}'

# Pretty print with jq
curl -s https://api.example.com/users | jq
```

**Usage with AI:**
```
Load my profile from ~/.ai/PROFILE.md

Run this curl command and analyze the response:
curl -s https://api.github.com/users/aradjdi | jq
```

---

## Observability Tools

### Grafana

**Access via UI, then ask AI:**
```
Load my profile from ~/.ai/PROFILE.md

Here's a screenshot of my Grafana dashboard.
Help me understand the metrics.
[Attach screenshot]
```

### Sentry

**Export error data:**
```
Load my profile from ~/.ai/PROFILE.md

Here are the top 10 errors from Sentry this week:
[Paste error list]

Help me prioritize and debug.
```

### DataDog/New Relic

**Query traces:**
```
Load my profile from ~/.ai/PROFILE.md

Here's a slow trace from DataDog:
[Paste trace]

Help me identify the bottleneck.
```

---

## Documentation Tools

### Notion

**MCP Support Coming Soon**

For now, copy-paste relevant docs:
```
Load my profile from ~/.ai/PROFILE.md

Here's our architecture doc from Notion:
[Paste doc]

Help me find the information about authentication.
```

### Confluence

**Export pages as Markdown:**
```
Load my profile from ~/.ai/PROFILE.md
Load knowledge from ~/docs/exported-confluence-page.md

Answer questions about our deployment process.
```

---

## Custom MCP Servers

### Build Your Own

**When to build:**
- Internal tool with no MCP server
- Custom API you frequently use
- Proprietary system

**Resources:**
- [MCP Specification](https://spec.modelcontextprotocol.io/)
- [MCP SDK](https://github.com/modelcontextprotocol/sdk)

**Example: Custom API Server**

```typescript
// my-mcp-server.ts
import { McpServer } from '@modelcontextprotocol/sdk';

const server = new McpServer({
  name: 'my-api',
  version: '1.0.0',
});

server.tool('search-users', async (args) => {
  const response = await fetch(`https://api.mycompany.com/users?q=${args.query}`);
  return response.json();
});

server.start();
```

---

## Security Best Practices

### API Keys

✅ **Do:**
- Use environment variables
- Rotate keys regularly
- Use least-privilege scopes
- Store in password manager

❌ **Don't:**
- Commit keys to git
- Share keys in conversations
- Use production keys for dev
- Grant unnecessary permissions

### Database Access

✅ **Do:**
- Use read-only credentials
- Connect to dev/staging only
- Use VPN for remote access
- Log all queries

❌ **Don't:**
- Connect to production via MCP
- Use admin credentials
- Expose connection strings
- Skip authentication

### File System

✅ **Do:**
- Review file operations
- Restrict to project directories
- Use version control
- Backup before destructive ops

❌ **Don't:**
- Grant full filesystem access
- Run untrusted scripts
- Modify system files
- Skip confirmation prompts

---

## Tool Selection Guide

| Tool | MCP Support | Alternative | Best For |
|------|-------------|-------------|----------|
| GitHub | ✅ Yes | GitHub CLI | Code, PRs, issues |
| Linear | ✅ Yes | Linear CLI | Issue tracking |
| Jira | ❌ No | Jira CLI | Enterprise issue tracking |
| Slack | ✅ Yes | Slack API | Team communication |
| PostgreSQL | ✅ Yes | psql + AI | Database queries |
| Figma | ✅ Yes | Figma API | Design files |
| Notion | ⏳ Coming | Copy/paste | Documentation |
| Confluence | ❌ No | Export MD | Documentation |
| Sentry | ⏳ Coming | API + AI | Error tracking |
| DataDog | ⏳ Coming | API + AI | Observability |

---

## Troubleshooting

### MCP Server Not Found

**Symptom:** AI says "MCP server not available"

**Solutions:**
1. Verify server is installed: `npm list -g | grep mcp`
2. Check config.json syntax
3. Restart AI assistant
4. Check server logs

### Authentication Failed

**Symptom:** "Invalid credentials" or "403 Forbidden"

**Solutions:**
1. Verify API key is correct
2. Check token expiration
3. Confirm required scopes/permissions
4. Regenerate token

### Slow Response

**Symptom:** MCP calls take too long

**Solutions:**
1. Reduce query scope
2. Use pagination
3. Add rate limiting
4. Cache frequent queries

---

## Next Steps

1. **Start small** - Install GitHub MCP first
2. **Test** - Try a simple query
3. **Add tools gradually** - One at a time
4. **Document** - Note what works for your team
5. **Share** - Help others set up

---

## Resources

- [MCP Specification](https://spec.modelcontextprotocol.io/)
- [MCP Server Directory](https://github.com/modelcontextprotocol/servers)
- [GitHub CLI](https://cli.github.com/)
- [Linear CLI](https://github.com/linearapp/linear-cli)
- [Jira CLI](https://www.npmjs.com/package/jira-cli)

---

**Need help?** Check [mcp/README.md](./mcp/README.md) for detailed MCP configuration.
