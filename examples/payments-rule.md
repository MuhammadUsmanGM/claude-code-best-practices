---
paths:
  - "services/payments/**/*.ts"
---

# Payment writes

- Use integer minor units with an explicit currency code.
- Bind each idempotency key to the authenticated account and operation.
- For a repeated key and identical request, return the original receipt.
- Reject changed amounts under an existing key.
- Test concurrent duplicates and assert that only one charge was issued.
- Use a fake processor. Keep payment details out of application logs.

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
