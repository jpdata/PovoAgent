# Project History

## Purpose

`PROJECT_HISTORY.md` is a concise, chronological record of notable events, decisions, and changes in a project. It preserves dates, rationale, and the sequence of events that would not belong in a current-state guide.

It complements—but does not duplicate—`PROJECT_CACHE.md`:

- The cache explains the **current** structure, purpose, relationships, contracts, flows, and constraints.
- The history explains **what happened, when, and why**, including significant decisions and changes.

## Lifecycle and Use

- Create `PROJECT_HISTORY.md` during Scaffold with an initial project setup milestone.
- Append entries after meaningful milestones, approved architectural/product decisions, significant changes, migrations, or releases.
- Do not log every task, routine code edit, or cache update.
- Preserve previous entries. Correct factual errors, but do not rewrite the timeline to reflect current architecture.
- Consult this file only when a task needs historical context, prior decision rationale, or event chronology. It is not a prerequisite for every task.
- If history must be recorded but the exact date or context is unknown, state that uncertainty; never invent entries while migrating an old cache.

## Entry Format

Use `templates/project-history.md` and add one row to the timeline for each notable event:

| Field | Guidance |
|---|---|
| Date | Date of the decision or completed event |
| Type | Milestone, Decision, Change, Migration, or Release |
| Event | Concise description of what happened |
| Rationale and impact | Why it happened and its material effect |
| Related artifacts | Relevant specifications, ADRs, releases, or files |

Link to detailed design records rather than repeating them. Keep current architectural explanations in `PROJECT_CACHE.md`.

## Deployment and Creation

The deploy scripts deliver `templates/project-history.md` to the target project's `templates/` directory alongside the cache schema. Pattern scaffold skills create the actual `PROJECT_HISTORY.md` in the project root.
