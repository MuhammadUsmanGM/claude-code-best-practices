# Enterprise and Org-Scale Patterns

Individual developers can pick up Claude Code and be productive in minutes. Scaling it across a 50-person team or a 500-person organization requires deliberate governance, configuration management, and access control. This guide covers the patterns that work at enterprise scale.

## The Configuration Hierarchy at Scale

Use [managed settings](https://code.claude.com/docs/en/settings) for enforced
policy. User-writable files are suitable for preferences and shared project
defaults. Confirm the applicable platform and management channel before rollout.

## Governance Framework

### Centralized policy management

For example, a team may restrict reads of project credential folders and
require deployment to happen outside developer sessions.

```json
{
  "permissions": {
    "deny": ["Read(./credentials/**)", "Read(./.env)", "Edit(./credentials/**)"]
  }
}
```

### Policy distribution

Use an administrator-controlled channel supported on the target operating
system. Test effective restrictions with synthetic data. Pair file rules
with least-privilege service identities and a separate deployment environment.

### Change management

Treat Claude Code policy changes like infrastructure changes:

1. Propose the change in a pull request to your policy repository
2. Review with security and platform engineering
3. Test in a staging group before rolling out org-wide
4. Communicate changes to developers with clear rationale
5. Monitor for unexpected breakage after rollout

## Access Control Patterns

### Tiered permission profiles

Different teams need different permission levels based on what they work on:

| Profile | Description | Key settings |
|---------|------------|-------------|
| **Standard** | Application development, no infra access | Default mode, allowlisted test/lint commands |
| **Elevated** | Backend services with database access | Standard + database MCP server, migration commands |
| **Infrastructure** | DevOps, platform, and SRE teams | Elevated + deploy commands, restricted to plan mode |
| **Restricted** | Security-sensitive repos (auth, payments) | Read-only tools, no bash, mandatory plan mode |

### Repository classification

Tag repositories by sensitivity level and auto-apply the appropriate permission profile:

```bash
# In your CI/CD or repo provisioning scripts
case "$REPO_CLASSIFICATION" in
  "public")
    cp policies/standard.json .claude/settings.json
    ;;
  "internal")
    cp policies/elevated.json .claude/settings.json
    ;;
  "restricted")
    cp policies/restricted.json .claude/settings.json
    ;;
esac
```

### MCP server allowlisting

Control which MCP servers developers can use:

- **Approved servers** -- Vetted by security, available to all teams
- **Team-specific servers** -- Internal tools scoped to specific teams
- **Blocked servers** -- Known-risky or redundant servers that should not be installed

Maintain an internal registry of approved MCP servers with version pinning.

## Shared Configuration at Scale

### Monorepo patterns

Large monorepos benefit from layered `CLAUDE.md` files:

```
company-monorepo/
  CLAUDE.md                    # Org-wide conventions
  .claude/settings.json        # Shared permissions
  services/
    auth/
      CLAUDE.md                # Auth-specific: security patterns, token handling
    payments/
      CLAUDE.md                # Payments: PCI compliance, audit logging
    frontend/
      CLAUDE.md                # Frontend: component library, design system
  packages/
    shared-types/
      CLAUDE.md                # Type conventions, export patterns
```

Each `CLAUDE.md` inherits from its parent and adds context specific to that area. Keep them focused -- 20-40 lines for package-level files, 40-80 lines for the root.

### Template repositories

Create starter templates that include pre-configured Claude Code settings:

```
org-service-template/
  CLAUDE.md                    # Standard service conventions
  .mcp.json                   # Reviewed project integrations
  .claude/settings.json       # Shared permission rules
```

When teams create new repositories from the template, they get a working Claude Code setup from the first commit.

### Configuration drift detection

Add a CI check that verifies Claude Code settings match your organization standards:

```yaml
# .github/workflows/claude-config-check.yml
name: Claude Config Compliance
on: [pull_request]
jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Validate Claude settings
        run: |
          # Check that required settings exist
          jq -e '.permissions.deny' .claude/settings.json
          # Check that blocked MCP servers are not present
          if [ -f .mcp.json ]; then
            jq -e '.mcpServers | has("blocked-server") | not' .mcp.json
          fi
          # Verify CLAUDE.md exists
          test -f CLAUDE.md
```

## Onboarding at Scale

### Self-service setup

Use the approved package channel and centrally managed policy. Verify the
installed version and effective permissions on one test machine first.

```bash
#!/bin/bash
# onboard-claude-code.sh -- run once per developer machine
set -euo pipefail

# Install Claude Code through the organization package manager.
# Apply enterprise settings through the managed policy service.
# Verify setup
claude --version
claude doctor
```

### Training and documentation

- Maintain an internal wiki page linking to this best practices repo
- Run quarterly "Claude Code office hours" for tips and Q&A
- Create a shared Slack channel for Claude Code questions and discoveries
- Publish curated CLAUDE.md examples from successful internal projects

### Usage monitoring

Track adoption and usage across the organization:

- **API key management** -- Issue team-level API keys to track spend per team
- **Usage dashboards** -- Use the Anthropic Console to monitor token consumption
- **Periodic reviews** -- Quarterly review of costs, common use cases, and ROI

## Compliance and Audit

### Audit logging with hooks

Use the [minimal audit handler](../examples/hook-scripts.md) as a starting
point. A local PostToolUse event only records a subset of activity.
Choose the retention period and approved destination before recording events.

### Data residency

- Verify that your Anthropic API region matches your data residency requirements
- Keep credentials outside the workspace and verify managed file restrictions.
- Review MCP server data flows to ensure no data leaves approved boundaries

### Incident response

When a security incident involves Claude Code:

1. Check the audit log for the affected user and time window
2. Review `git log` for commits made during the session
3. Inspect MCP server logs for external API calls
4. Revoke and rotate any credentials that may have been exposed
5. Update enterprise policies to prevent recurrence

## See Also

- [Team Setup](team-setup.md) -- Sharing configs and onboarding teammates
- [Security Practices](security-practices.md) -- Secrets management and safe permission patterns
- [Permission Modes](permission-modes.md) -- Understanding permission levels
- [CI and Automation](ci-and-automation.md) -- Running Claude Code in pipelines

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
