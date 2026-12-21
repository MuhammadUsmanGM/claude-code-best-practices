# Laravel service

## Project

<!-- edit --> Record the business domain, primary maintainer and local prerequisites.
This starter assumes Laravel with PHPUnit or Pest. Verify commands against the repository before use.

## Commands

| Purpose | Local command |
| --- | --- |
| Run tests | `php artisan test` |
| Check the project | `vendor/bin/pint --test` |

Use an isolated test database and dummy service credentials.
Read the test configuration before invoking either command.
Record any unavailable services in the handoff.

## Architecture

- Start in `app/Http/` and trace the route, Form Request, policy and JSON Resource.
- Keep HTTP handling thin and put business invariants in the domain layer.
- Follow an adjacent endpoint for naming, response shape and exception handling.
- For write operations, use validated fields only and enforce ownership via the policy.
- Review mass assignment and eager loading. Keep queue dispatch after the transaction commits.

## Testing

1. Capture a passing baseline for a neighboring endpoint.
2. Add a failing regression for the requested behavior.
3. Verify the success response and persisted state.
4. Cover a forbidden owner and an invalid request body.
5. Assert rejected requests leave stored data unchanged.

## Do not

- Do not run migrations against shared databases or change credentials.
- Do not expose internal errors, secrets or full request bodies in logs.
- Do not change public contracts without coordinating with consumers.
- Do not silently skip checks. Report the command and failure.

## Review

Use `/add-resource` for a new endpoint. Summarize the route, policy,
test results and rollback implications in the handoff.

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
