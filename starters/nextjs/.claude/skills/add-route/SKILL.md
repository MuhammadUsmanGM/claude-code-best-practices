---
name: add-route
description: Use when adding a Next.js endpoint with request validation, authorization and regression coverage.
allowed-tools: Read, Glob, Grep, Edit, Write
---

# Add a Next.js endpoint

Request from the caller

```text
$ARGUMENTS
```

1. Identify a nearby endpoint under `app/`. Trace the route handler, schema and session helper.
2. Confirm the HTTP method, owner, response fields and expected errors.
   Ask for any missing contract decision before changing files.
3. Start with a failing test. Include a missing session and a malformed payload.
4. Follow existing project patterns and check authorization on the server and return only public fields.
5. Keep private data out of shared caches. Confirm the route runtime supports its dependencies.
6. Request a run of `npm test` and `npm run lint` in the test environment.
   Report which checks actually ran. Leave deployment and schema changes for review.

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
