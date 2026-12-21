---
name: add-controller
description: Use when adding a Spring Boot endpoint with request validation, authorization and regression coverage.
allowed-tools: Read, Glob, Grep, Edit, Write
---

# Add a Spring Boot endpoint

Request from the caller

```text
$ARGUMENTS
```

1. Identify a nearby endpoint under `src/main/java/`. Trace the controller, request DTO, service and repository.
2. Confirm the HTTP method, owner, response fields and expected errors.
   Ask for any missing contract decision before changing files.
3. Start with a failing test. Include a validation error and a forbidden request.
4. Follow existing project patterns and validate the DTO and authorize the resource before entering the write transaction.
5. Keep transaction boundaries in the service. Test error mapping with MockMvc.
6. Request a run of `./mvnw test` and `./mvnw verify` in the test environment.
   Report which checks actually ran. Leave deployment and schema changes for review.

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
