---
name: add-resource
description: Use when adding a Laravel endpoint with request validation, authorization and regression coverage.
allowed-tools: Read, Glob, Grep, Edit, Write
---

# Add a Laravel endpoint

Request from the caller

```text
$ARGUMENTS
```

1. Identify a nearby endpoint under `app/Http/`. Trace the route, Form Request, policy and JSON Resource.
2. Confirm the HTTP method, owner, response fields and expected errors.
   Ask for any missing contract decision before changing files.
3. Start with a failing test. Include a forbidden owner and an invalid request body.
4. Follow existing project patterns and use validated fields only and enforce ownership via the policy.
5. Review mass assignment and eager loading. Keep queue dispatch after the transaction commits.
6. Request a run of `php artisan test` and `vendor/bin/pint --test` in the test environment.
   Report which checks actually ran. Leave deployment and schema changes for review.

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
