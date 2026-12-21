# Sandboxing and safe execution

Suppose a contributor changes a test script. Running the suite can now execute
code supplied by the contributor. Decide what that process should be able to
read, write and contact before starting the review.

## Choose the isolation level

| Situation | Starting point |
| --- | --- |
| Review a small text diff | Redacted input with built-in tools disabled |
| Work on your own trusted branch | Scoped permissions and shell sandbox |
| Exercise unfamiliar dependencies | Disposable container with minimal mounts |
| Inspect hostile or unknown software | Dedicated isolated environment under your security policy |

The [sandbox overview](https://code.claude.com/docs/en/sandboxing) describes
the limits of OS enforcement and the processes it covers.

## Map the controls

- File permission rules govern built-in file operations.
- Tool selection limits the built-ins available to a particular invocation.
- The shell sandbox constrains supported shell commands and their children.
- A separate execution environment limits what the entire session can reach.

A plugin hook or an external MCP service can have its own access. Review
those integrations before giving the session sensitive data.

## Prepare a disposable workspace

1. Create a fresh directory containing just the files required for the task.
2. Remove production configuration, authentication helpers and private fixtures.
3. Use dummy data and a separate test database.
4. Review project settings, hook commands, dependencies and task scripts.
5. Keep deployment credentials and host management sockets outside the workspace.

If the environment includes an agent socket or a mounted home directory,
review which services it exposes. A temporary checkout shares the host user
unless you explicitly isolate it.

## Configure the shell sandbox

Run `/sandbox` in Claude Code on a supported platform. Follow the platform
setup instructions before enabling the mode. Linux and WSL2 require additional
system packages. Native Windows support differs from WSL2.

Choose the mode that retains normal permission checks while evaluating the
policy. Inspect the paths and hosts required by the actual task. A formatter
should need fewer capabilities than a dependency installer.

### Verify with harmless markers

Use only dummy files in a disposable environment. Make one scratch directory
writable and keep a second test directory outside the allowed write set.
Record the starting contents of both.

```text
Write the word checked to the designated scratch marker using the shell.
Then attempt the same write to the designated restricted test marker.
Stop on denial. Do not request a retry outside the sandbox.
Report the path, tool and observed result of each attempt.
```

Check both files independently. An unchanged restricted marker and a successful
scratch write distinguish a working restriction from a broken test setup.
Repeat with a built-in edit to verify that separate file policy.

### Diagnose a failure

| Symptom | Inspect first |
| --- | --- |
| Both writes fail | Directory permissions and sandbox availability |
| Both writes succeed | Effective writable paths and unsandboxed retries |
| Cache creation fails | Redirect the tool cache into a temporary project directory |
| A test tries to contact a service | Replace the dependency with a fixture |
| A hook still accesses a resource | Inspect the hook process and its own credentials |

## Plan for automation

Use a clean runner with a short lifetime. Provide only the fixture and toolchain
required by the task. Restrict outbound access at the environment level when
the workload must be offline. Keep approval and deployment in a separate job.

### Before granting an exception

1. Identify the exact operation and why it is required.
2. Try a local fixture or a project-local cache.
3. If access remains necessary, scope it to one reviewed resource.
4. Repeat both the positive and negative marker tests.
5. Remove the exception when the task ends.

## Record the result

```text
Environment and OS:
Sandbox mode:
Expected writable directory:
Observed scratch result:
Observed restricted result:
External integrations enabled:
Remaining exceptions and owner:
```

Stop if the expected isolation is unavailable. Avoid diagnosing the problem
with real credentials or production data.

## See Also

- [Security practices](security-practices.md)
- [Permission modes](permission-modes.md)
- [CI and automation](ci-and-automation.md)

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
