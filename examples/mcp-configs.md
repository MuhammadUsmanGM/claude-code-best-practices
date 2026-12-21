# Example MCP Server Configurations

These project-level `.mcp.json` examples demonstrate transport and scope.
Substitute an approved service. Each example assumes a reviewed implementation.
See [MCP servers](../guides/mcp-servers.md) for access checks.

## Remote HTTP server

```json
{
  "mcpServers": {
    "issues": {
      "type": "http",
      "url": "${ISSUE_TRACKER_MCP_URL}"
    }
  }
}
```

Configure the approved URL in the environment. Use the service's supported
authentication flow and a read-only identity when reviewing tickets.

## Local stdio server

```json
{
  "mcpServers": {
    "schema": {
      "command": "node",
      "args": ["tools/schema-server.mjs"],
      "env": {"SCHEMA_FILE": "fixtures/schema.json"}
    }
  }
}
```

This pattern assumes a local server that reads a schema fixture. Keep real
database credentials outside the process. Review the implementation before
starting it.

## Custom Project Server

You can write a minimal MCP server to expose project-specific tools. Here is a TypeScript example that provides a `lookup_user` tool.

`tools/mcp-user-lookup.ts`:

```typescript
import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { z } from "zod";

const server = new McpServer({ name: "user-lookup", version: "1.0.0" });

server.tool("lookup_user", { email: z.string().email() }, async ({ email }) => {
  const user = { found: email === "demo@example.org" }; // your DB logic
  return {
    content: [{ type: "text", text: JSON.stringify(user, null, 2) }],
  };
});

const transport = new StdioServerTransport();
await server.connect(transport);
```

Register it in `.mcp.json` with a reviewed local TypeScript runner:

```json
{
  "mcpServers": {
    "project-tools": {
      "command": "node",
      "args": ["--import", "tsx", "tools/mcp-user-lookup.ts"]
    }
  }
}
```

## Verify both scopes

Use `claude mcp list` and `/mcp` to inspect the active servers. Make a request
using synthetic data and confirm only the expected fields are returned.
Review server logs for unexpected payloads. Revoke test credentials afterwards.

## See Also

- [MCP Servers Guide](../guides/mcp-servers.md) — how MCP works, configuration details, and troubleshooting
- [Security Practices](../guides/security-practices.md) — credential management and access control
- [Team Setup](../guides/team-setup.md) — sharing MCP configurations across a team

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
