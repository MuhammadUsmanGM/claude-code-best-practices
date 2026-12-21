# Debugging a production regression in a legacy codebase

A checkout request returns a timeout. A retry sometimes creates a second
receipt. The application spans a web client, an old HTTP service, a queue
worker and a database. Start by locating the duplicate effect.

This example uses fictional data. Perform reproduction in a disposable test
environment. Follow the incident owner's process for live mitigation.

## Start with the smallest evidence set

Collect a redacted timeline with relative times and synthetic identifiers.
Keep raw customer payloads and production credentials outside the session.

| Time | Component | Evidence |
| --- | --- | --- |
| 0 ms | Web | Submit order A with request key K |
| 120 ms | API | Insert receipt R1 |
| 150 ms | Worker | Payment event delivered for R1 |
| 2,000 ms | Web | Response deadline expires |
| 2,100 ms | Web | Retry order A with key K |
| 2,220 ms | API | Insert receipt R2 |

Two receipt IDs prove duplicate persistence. They do not prove two charges.
Check provider records through the incident team's approved process.

## Map one execution path

Start in read-only mode. Open just the route, persistence call and retry
handler. Introduce the worker only if a downstream duplicate is observed.

```text
Trace the checkout request from the handler to the first durable write.
List the key used for deduplication at each boundary.
Cite one path and symbol per step. Separate observed code from hypotheses.
Do not edit files, access production or execute project scripts.
```

Record a short map as you progress.

| Boundary | Question | Next evidence |
| --- | --- | --- |
| Browser to API | Is K unchanged? | Request serialization test |
| Handler to storage | Is K scoped to the account? | Insert parameters |
| Database | Can two requests both win? | Actual uniqueness constraints |
| Outbox | Can two events share an ID? | Event creation transaction |
| Worker | Is delivery retried? | Consumer deduplication test |

## Establish a baseline before refactoring

Legacy behavior can be intentional. Write a characterization test for a
successful order, including response status, receipt fields and events.
Ask the owner about unexpected fields before removing them.

### Reproduce the missing response

1. Substitute a fake processor and a local database.
2. Submit order A once and pause after persistence.
3. Drop the response before the client sees it.
4. Submit the same request again with the same key.
5. Assert receipt identity, row count and processor call count separately.

### Check the race

Use a barrier to start two writes together. A sequential retry test can pass
even when concurrent requests both observe a missing row. Avoid sleeps that
depend on machine speed. Repeat with the same key on two different accounts.

## Compare explanations

| Candidate | What would support it | What would weaken it |
| --- | --- | --- |
| Client regenerates K | Keys differ on the wire | Captured keys match |
| Server discards K | Persistence input lacks K | K reaches the insert |
| Check and insert race | Concurrent case fails alone | One atomic claim wins |
| Worker redelivery | Same event processed twice | Two distinct receipt rows |

Change one boundary at a time. If a uniqueness constraint is required,
audit existing duplicates and coordinate migration and rollback separately.
Avoid combining data repair with the incident patch.

## Keep context useful across sessions

When the investigation reaches a new subsystem, preserve a short handoff.
Link the redacted fixture and focused test. Drop repeated logs and unrelated
search results. Ask the next session to verify assumptions against the files.

```text
Observed: two receipts for the same account and request key.
Unknown: whether the processor received two requests.
Reproduction: checkout retry after a lost response.
Next check: concurrent insert against the test database.
Do not change: public response shape, production data or deployment settings.
```

## Verify and hand off

Run the original reproduction, normal checkout, changed payload under the
same key, account isolation and concurrent cases. Compare emitted event counts.
Document the exact checks skipped because a dependency was unavailable.

Define a rollout signal with the incident owner. For this example, monitor
duplicate receipts per distinct account and request key alongside error rates.
Agree on a rollback threshold before deployment. A rollback may leave existing
duplicate data behind. Track reconciliation separately.

## See Also

- [Debugging](debugging.md)
- [Context management](context-management.md)
- [Testing workflows](testing-workflows.md)
- [Migration guide](migration-guide.md)

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
