---
name: add-view
description: Use when adding a Django endpoint with request validation, authorization and regression coverage.
allowed-tools: Read, Glob, Grep, Edit, Write
---

# Add a Django endpoint

Request from the caller

```text
$ARGUMENTS
```

1. Identify a nearby endpoint under `apps/<domain>/`. Trace the URL pattern, serializer and permission class.
2. Confirm the HTTP method, owner, response fields and expected errors.
   Ask for any missing contract decision before changing files.
3. Start with a failing test. Include a cross-tenant request and an invalid serializer field.
4. Follow existing project patterns and scope the queryset to the requesting tenant and verify object-level access.
5. Check for N+1 queries with assertNumQueries. Review migrations separately.
6. Request a run of `python manage.py test` and `python manage.py check` in the test environment.
   Report which checks actually ran. Leave deployment and schema changes for review.

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
