---
agent: PovoAgent
description: 'Start change intake for an existing project. Produces CHANGE_REQUEST.md or BUG_REPORT.md.'
---

# Change Intake

Start the PovoAgent change-intake workflow for an existing project.

1. Use `PROJECT_CACHE.md` as an optional orientation map for current structure and semantics; verify relevant facts against source. Do not assess freshness by age.
2. Invoke the [change-intake skill](../skills/change-intake/SKILL.md) to determine the change type: Feature, Modification, Bug Fix, Refactor, or Assessment.
3. Produce `CHANGE_REQUEST.md` or `BUG_REPORT.md` depending on the change type.
4. Route to the appropriate lightweight workflow after user approval.

Consult `PROJECT_HISTORY.md` only if historical context is relevant; it is not required for routine intake.
