# Project Cache

> **Purpose:** A living, semantic description of the project's current state. Explain what each important area contains, why it exists, how it relates to other areas, and which boundaries, contracts, and flows it owns. This is working context for understanding the project, not a record of changes.
>
> **Lifecycle:** Create during Scaffold for a new project or during Assessment for an existing project. Keep it aligned with the current implementation whenever a meaningful structural or behavioral change affects the project's organization or contracts. Rewrite outdated descriptions; do not append dated updates.
>
> **DO NOT USE AS A CHANGE LOG.** Record notable events, decisions, and changes in `PROJECT_HISTORY.md` instead. Reading the history is not required for routine work.

---

## Project Identity

| Field | Current value |
|---|---|
| Project | <project name> |
| Pattern / technology | <technology pattern and main frameworks> |
| Architecture style | <Clean Architecture | Vertical Slice Architecture | other> |

---

## Project Shape and Purpose

<Describe the project's overall purpose, major runtime/buildable units, and how they fit together. Explain the chosen architecture in the context of this project rather than copying generic pattern definitions.>

### Areas and Components

| Area / component | Location | What it contains and why it exists | Relationships, ownership, or boundaries |
|---|---|---|---|
| <area or component> | `<path>` | <responsibility and purpose> | <what it owns, uses, exposes, or must not depend on> |

### Architecture and Dependency Flow

<Explain the normal flow through the system (for example request → endpoint → application handler → domain rule → persistence) and the allowed dependency direction. For Clean Architecture, describe the actual layer boundaries. For Vertical Slice Architecture, describe slice ownership and the permitted cross-slice contract path. Include a concise diagram when it clarifies the real implementation.>

```text
<current project-specific flow or dependency diagram>
```

---

## Domain and Product Model

### Core Concepts

| Concept / aggregate | Meaning and responsibility | Invariants / lifecycle | Related areas |
|---|---|---|---|
| <concept> | <business meaning; not just class name> | <current rules and state transitions> | <slices, layers, or components> |

### Important Business Flows

| Flow | Trigger and purpose | Main steps / components | Contracts, outcomes, or failure boundaries |
|---|---|---|---|
| <flow> | <why it happens> | <ordered components> | <observable outcome and relevant limits> |

---

## Contracts, Boundaries, and Constraints

### Public and Internal Contracts

| Contract / boundary | Owner / definition | Consumers / implementation | Meaning and compatibility constraints |
|---|---|---|---|
| <API, interface, event, schema, or module boundary> | <owner> | <consumers or implementers> | <what it guarantees and what it does not> |

### Current Decisions and Constraints

| Current decision or constraint | Rationale / impact | Affected areas |
|---|---|---|
| <active choice or constraint> | <why it exists and what it limits> | <areas> |

> Include only decisions and constraints that still describe the current system. Keep their chronology and superseded alternatives in `PROJECT_HISTORY.md`.

---

## Operational and Integration Context

| Concern | Current implementation | Relationship / limitation |
|---|---|---|
| Entry points and startup | <main entry points and bootstrapping> | <how execution begins and is wired> |
| Persistence and data | <stores, schemas, migrations> | <ownership and data flow> |
| External integrations | <services, APIs, queues> | <adapters, contracts, and failure boundaries> |
| Configuration and deployment | <important configuration locations> | <environment-specific behavior or constraints> |
| Cross-cutting concerns | <authentication, logging, errors, observability, etc.> | <where each concern is implemented and applied> |

---

## Navigation Index

Use this as a compact map to locate implementation details. Explain semantic relationships in the sections above; do not turn this index into a substitute for them.

### Key Files and Directories

| Path | Role in the current system | Related area / flow |
|---|---|---|
| `<relative path>` | <why this file or directory matters> | <component or flow> |

### Key Symbols (optional)

| Symbol | Kind | File | Responsibility / relationship |
|---|---|---|---|
| <symbol> | <class, interface, handler, provider, route, etc.> | `<relative path>` | <what it represents and who uses it> |

### Tests

| Test location | Behaviors / boundaries verified | Related implementation |
|---|---|---|
| `<directory or project>` | <what the tests protect> | <areas, flows, or contracts> |

---

## Maintenance Rules

- Treat this file as a description of the **current** project, not a chronology.
- Prioritize purpose, ownership, dependencies, flows, contracts, and constraints over exhaustive symbol or file inventories.
- Validate affected descriptions against the implementation; do not preserve outdated content for historical completeness.
- When a meaningful change alters responsibilities, architecture, flows, contracts, or constraints, revise the relevant sections and the current-state summary.
- Do not add update dates, expiration dates, freshness states, assessment IDs, refresh logs, or chronological change entries.
- Do not read `PROJECT_HISTORY.md` by default. Consult it only when historical rationale, prior decisions, or a sequence of events is relevant to the task.
- A cache can be useful regardless of its last update date, but verify the relevant facts against the current source whenever correctness depends on them.
