# Project Cache System

> **Status:** Active  
> **Applies to:** All supported platforms and technology patterns
> **Template:** `templates/project-cache.md`

## Copilot discovery

In a [Copilot deployment](copilot-chat-deploy.md), resolve `PROJECT_CACHE.md` and `templates/project-cache.md` from the project root, not relative to an agent, prompt or skill. The cache is not automatically loaded as repository instructions. Read relevant sections when needed and verify them against source.

## Purpose

`PROJECT_CACHE.md` is a living, semantic description of a project's **current structure and meaning**. It helps an agent understand:

- What the major areas and components contain and why they exist.
- How architecture layers, feature slices, modules, and runtime units relate.
- Where responsibilities, ownership, dependency directions, and boundaries lie.
- How important user, data, and integration flows move through the system.
- Which contracts, invariants, active constraints, and integration assumptions apply.

It is working context—not a change log, assessment trail, or exhaustive source-code inventory. A useful cache explains the system's shape and semantics before providing a compact navigation index. The description should be specific to the actual project, not generic architecture boilerplate.

## Relationship to Project History

`PROJECT_CACHE.md` and `PROJECT_HISTORY.md` serve different purposes:

| File | Answers | Content |
|---|---|---|
| `PROJECT_CACHE.md` | “What is the project now, and how does it work?” | Current structure, component purpose, relationships, flows, contracts, constraints, and navigation |
| `PROJECT_HISTORY.md` | “What happened, when, and why?” | Chronological record of notable events, decisions, and changes |

Do not copy a chronological event log into the cache. The cache may state a decision that is still active and relevant to the present system, but omit its date and superseded alternatives; retain chronology and rationale in the history or a detailed ADR. Routine tasks do not need to read the history. Read it only when historical context is relevant.

## Lifecycle

### Creation

- **New projects:** The relevant `<pattern>-scaffold` skill creates an initial cache after the actual scaffolded structure is verified. Describe what currently exists. Clearly mark planned-but-not-yet-implemented areas as planned rather than presenting them as existing components.
- **Existing projects:** The `analysis` skill creates or reconciles the cache as part of an approved project assessment. It must validate descriptions against the source and conventions.
- The initial `PROJECT_HISTORY.md` is also created at scaffold with a concise project setup milestone. It is a separate artifact with a separate lifecycle.

### Use

1. If `PROJECT_CACHE.md` exists, read it as a starting map when it is useful for the task.
2. Check the relevant claims against source files, configuration, and current project artifacts whenever accuracy matters—especially in the affected areas.
3. If it is absent, explore the project directly. Generate it only when the workflow calls for it or the user wants one.
4. Do not mark the cache stale or request reassessment solely because a period of time has elapsed. Age alone does not make its content invalid.
5. Do not read `PROJECT_HISTORY.md` by default. Consult it only when chronology or prior decision rationale is needed.

### Update

When a completed change materially alters the project's structure or meaning, revise the affected current-state descriptions in `PROJECT_CACHE.md`:

- Rewrite sections to describe the resulting state; remove superseded information rather than appending dated updates.
- Update component purpose, ownership, relationships, dependency flow, contracts, invariants, constraints, and navigation where affected.
- Keep the cache proportionate. Routine edits that do not change the semantic project model do not require a cache update.
- For a notable milestone, decision, or significant change, append a concise chronological entry to `PROJECT_HISTORY.md` as appropriate. A history entry does not replace updating current-state context.
- A major assessment or restructuring may warrant a full reconciliation of the cache.

## Authoring the Cache

Use `templates/project-cache.md`. Start with a concise explanation of the whole project, then document actual areas and relationships. Prefer these questions:

1. What does this project do, and what are its major deployable or runtime units?
2. What does each important area own, and why is it separate?
3. Which directions may dependencies flow? Which dependencies are prohibited?
4. What calls, events, data, or user actions cross the boundaries—and through which contracts?
5. What are the core domain concepts, invariants, and important state transitions?
6. Where do startup, persistence, external integrations, configuration, and cross-cutting concerns live?
7. Which current constraints or decisions materially shape implementation?

Include file and symbol indexes as compact navigation aids, not as the cache's primary content. Avoid asserting exact file counts unless they are useful and maintained.

## Assessment Workflow Integration

For `analysis` Mode 2, the approved assessment can generate or update the cache. The assessment report records findings and recommendations; the cache describes the reconciled current structure and semantics. Do not treat an assessment ID, assessment date, or prior cache version as cache content.

## Deployment

The deploy scripts copy both `templates/project-cache.md` and `templates/project-history.md` into the target project's `templates/` directory. Scaffold and lifecycle instructions can therefore use the same templates in the deployed project; template copies are starting schemas, not project-specific generated files.

## Migration

When an existing `PROJECT_CACHE.md` contains a freshness/expiration header or a **Cache Refresh Log**, remove those fields and the log. Rebuild the content as a current-state explanation, preserving only still-valid architectural facts, relationships, contracts, and constraints. Move historically meaningful event/decision/change entries to `PROJECT_HISTORY.md`, preserving dates and context where available. Do not fabricate unknown history.

## Related Files

| File | Role |
|---|---|
| `templates/project-cache.md` | Current-state semantic cache schema |
| `templates/project-history.md` | Optional chronological history schema |
| `skills/analysis/SKILL.md` | Full cache generation/reconciliation during assessment |
| `skills/change-intake/SKILL.md` | Optional cache-first project orientation |
| `skills/design/SKILL.md` | Architecture and boundary context |
| `skills/specification/SKILL.md` | Domain and contract context |
| `skills/implementation/SKILL.md` | Cache maintenance after meaningful structural changes |
| `skills/testing/SKILL.md` | Cache maintenance when test structure or coverage map changes materially |
| `skills/review/SKILL.md` | Cache reconciliation when review confirms a current-state change |
| `<pattern>-scaffold` skills | Initial cache and history creation |
| `platforms/` and `templates/` agent instructions | Deployed workflow rules |
| `deploy.ps1`, `deploy.sh` | Deliver cache and history schemas to target projects |
