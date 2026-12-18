---
agent: PovoAgent
description: 'Run a structured code review: SOLID, decoupling, conventions, and pattern correctness.'
---

# Code Review

Run the PovoAgent review workflow.

1. Use `PROJECT_CACHE.md` as an orientation map for current architecture and component semantics; verify relevant details against the implementation.
2. Invoke the [review skill](../skills/review/SKILL.md) (delegates to the reviewer sub-agent).
3. Check: SOLID compliance, layer decoupling, convention adherence, pattern correctness, and test coverage.
4. Report blocking violations vs. non-blocking suggestions.
5. Do not modify code — produce a review report with findings and recommended fixes.
