# MCP (Model Context Protocol) Configuration

This directory contains configuration for MCP servers that provide AI assistants with access to external tools and data sources.

## What is MCP?

Model Context Protocol (MCP) allows AI assistants to interact with external systems like GitHub, databases, file systems, and APIs through a standardized interface.

## Available Configurations

### GitHub Integration
See [github.json](./github.json) for configuration.

Provides access to:
- Repository information
- Issues and pull requests
- Code search
- Commit history

### File System
Local file system access for reading project files and documentation.

## Setup

### For Claude Desktop

Add to `~/Library/Application Support/Claude/claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "github": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-github"],
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "<your-token>"
      }
    },
    "filesystem": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem", "/path/to/your/workspace"]
    }
  }
}
```

### For GitHub Copilot

MCP support in VS Code Copilot is evolving. Check latest documentation.

### For Custom Clients

See individual JSON files for server-specific configuration.

## Security

- **Never commit tokens or credentials** to this repository
- Store sensitive values in environment variables or secure credential stores
- Use `.gitignore` to exclude credential files
- Use read-only tokens when possible

## Adding New MCP Servers

1. Create a configuration file (e.g., `postgres.json`)
2. Document required environment variables
3. Add setup instructions to this README
4. Test the configuration

## Useful MCP Servers

- **@modelcontextprotocol/server-github** - GitHub integration
- **@modelcontextprotocol/server-filesystem** - File system access
- **@modelcontextprotocol/server-postgres** - PostgreSQL queries
- **@modelcontextprotocol/server-slack** - Slack integration
- **@modelcontextprotocol/server-google-drive** - Google Drive access

## References

- [MCP Documentation](https://modelcontextprotocol.io)
- [MCP Server Registry](https://github.com/modelcontextprotocol/servers)
- [Claude MCP Guide](https://docs.anthropic.com/claude/docs/model-context-protocol)
