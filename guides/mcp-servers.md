# Setting Up MCP Servers

The Model Context Protocol (MCP) extends Claude Code with additional tools and data sources. By connecting MCP servers, you can give Claude access to databases, APIs, file systems, and custom functionality beyond its built-in capabilities.

## What Is MCP?

MCP is an open protocol that defines how AI assistants communicate with external tool providers. Each MCP server exposes a set of tools that Claude Code can call, just like its built-in tools. The protocol handles discovery, invocation, and result formatting automatically.

Key concepts:

- **MCP Server** — A process that exposes tools over the MCP protocol
- **Transport** — How Claude Code communicates with the server (stdio or HTTP)
- **Tool** — A single capability the server provides (e.g., "query database", "list files")

## Configuring MCP Servers

Use `.mcp.json` at the project root for shared servers. User and local
definitions are stored in `~/.claude.json`. Check the [MCP reference](https://code.claude.com/docs/en/mcp)
for current transports, scopes and approval behavior.

```json
{
  "mcpServers": {
    "catalog": {
      "type": "http",
      "url": "${CATALOG_MCP_URL}"
    }
  }
}
```

Set the URL to an approved endpoint for your environment. Keep credentials out
of version control. Verify the server identity and available operations in
`/mcp` before granting access.

## Choose the smallest integration

| Task | Capability to request | Leave out |
| --- | --- | --- |
| Triage an issue | Read the named repository | Write access and organization administration |
| Inspect a schema | Read approved metadata | Production customer rows |
| Debug a trace | Fetch redacted events | Full request and response bodies |
| Search local files | Read the selected directory | Home directory and credential stores |

For local processes, review the executable and lock its dependencies. A server
launched under your account can inherit more access than its tool descriptions
suggest. For remote integrations, check what input leaves the machine.

## Creating Custom MCP Servers

Start with a small interface and a deterministic fixture. For example, expose
a lookup that returns a service owner from an approved catalog. Limit the result
to the fields the caller needs. Reject unknown service names with a structured
error. Keep operational logs off stdout for stdio servers.

See [building custom servers](building-custom-mcp-servers.md) for implementation
and [configuration examples](../examples/mcp-configs.md) for registration.

## Handling Large Tool Results

By default, Claude Code truncates oversized MCP tool results to keep the model's context manageable. For a `list_files` call that returns 30 entries, this is a feature. For a database schema dump or a CSV that the model needs to reason over in full, it is the difference between a useful answer and a wrong one.

Claude Code v2.1.139 added a per-result override: an MCP server can annotate its response with `_meta["anthropic/maxResultSizeChars"]` to request a higher cap, up to 500,000 characters. Claude Code honours the annotation per-call; you do not configure it client-side.

### When to bump the cap

| Tool result | Default truncation is... | Set the cap to... |
|-------------|--------------------------|-------------------|
| Listing 20 services | Fine | Don't override |
| Recent 100 log lines | Fine | Don't override |
| Full database schema (`information_schema`) | Probably cut mid-table | 100K -- 250K |
| Large query result for analysis | Cut to ~the first page | Up to 500K, paginate if larger |
| Full file tree of a 5K-file monorepo | Cut after a few directories | 200K |
| Production stack trace with full request context | Usually fine | Don't override |

Rule of thumb: only override when the model needs the *entire* result to reason correctly. Pagination or filtering at the server is almost always better than maxing out the cap.

### Setting the annotation

If you maintain the server, set the annotation on the response. See [Building Custom MCP Servers](building-custom-mcp-servers.md) for full code samples. If you do not maintain the server, file an issue upstream -- this is a server-side setting, not a Claude Code config.

## Debugging MCP Issues

Common problems and solutions:

- **Server not appearing** — Restart Claude Code after changing settings. Check that the command is in your PATH.
- **Tools not loading** — Run the server command manually in a terminal to see startup errors.
- **Authentication failures** — Verify environment variables are set correctly. Tokens may have expired.
- **Timeout errors** — The server may be slow to start. Check for missing dependencies or network issues.
- **Permission denied** — Ensure the server binary is executable and any referenced paths are accessible.

Enable verbose logging by running Claude Code with `--mcp-debug` to see the full MCP communication.

## Review before enabling a server

1. Identify who publishes and operates it.
2. Inspect requested scopes and the effective identity of the process.
3. Test a known, synthetic record in an isolated environment.
4. Test a forbidden action and confirm it is denied by the service.
5. Document how to revoke access and remove the integration.

## Security Considerations

- Never commit API keys or tokens in `.mcp.json`. Use environment variable references or a separate `.env` file.
- Scope filesystem access to the minimum directories needed.
- Review third-party MCP servers before installing — they run with your user permissions.
- Use project-level settings for project-specific servers and global settings only for universally useful tools.

## See Also

- [Getting Started](getting-started.md) — Basic Claude Code setup
- [Hooks](hooks.md) — Another way to extend Claude Code behavior
- [IDE Integration](ide-integration.md) — Using MCP servers alongside your editor
- [CLAUDE.md Guide](claude-md-guide.md) — Documenting MCP tools for your team
- [Building Custom MCP Servers](building-custom-mcp-servers.md) -- Full guide to designing and building your own MCP servers
- [Security Practices](security-practices.md) -- Keeping MCP credentials safe
- [MCP Config Examples](../examples/mcp-configs.md) -- Project registration examples

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
