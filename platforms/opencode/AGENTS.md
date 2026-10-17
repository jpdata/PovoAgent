# Project Instructions

## Project Context

This project uses the PovoAgent AI framework. It follows decoupled architecture principles with separation between presentation (UI), business logic, and backend. Refer to `conventions.md` for technology-specific rules and `povo` agent for the development lifecycle.

## Default Operating Procedure

For every user request, regardless of complexity, follow this mandatory sequence:

1. **Analyze** — Understand the request. Identify what is being asked, what context is needed, and what the scope of impact is. Read relevant project documents (cache, intake, specs) before acting.
2. **Plan** — Outline the approach before writing code or modifying files. Describe the phases, files to touch, and sequence of actions. Present the plan to the user for explicit confirmation before executing.
3. **Interview** — When any part of the request is ambiguous, incomplete, or has multiple valid interpretations, ask clarifying questions before proceeding. Never assume or guess when the requirement is unclear. Prefer asking one focused question at a time.
4. **Execute** — Only after analysis is complete, the plan is approved, and all ambiguities have been resolved, proceed with implementation.

This procedure applies to all interactions — new features, bug fixes, refactors, assessments, simple questions, or any other request. The depth of each step scales with the complexity of the request, but no step is ever skipped.

## Architecture Rules

- Frontend and backend must be fully decoupled. Communication only through defined APIs/contracts.
- Within the frontend, presentation (UI) must be decoupled from business logic and backend interaction.
- UI changes must not require modifications to business logic or backend communication.
- Apply MVVM or Clean Architecture patterns to enforce separation of concerns.

## SOLID Principles

All code must comply with SOLID:
- **Single Responsibility:** One class = one reason to change.
- **Open/Closed:** Extend via abstractions, don't modify existing code.
- **Liskov Substitution:** Implementations must be interchangeable through their interfaces.
- **Interface Segregation:** Small, focused interfaces. No unused dependencies.
- **Dependency Inversion:** Depend on abstractions, not concretions. DI for all cross-layer communication.

## Design Patterns

- **Required:** Repository, Dependency Injection, Use Case/Interactor.
- **Recommended (when applicable):** Factory, Strategy, Observer, Adapter, Facade, Builder.
- Do not force patterns where they add unnecessary complexity.

## Project Lifecycle

Every project follows these phases in strict order:

1. **Analysis** → Produces an Analysis Plan document.
2. **Design** → Produces Architecture & API design documents.
3. **Implementation** → Produces working decoupled code.
4. **Testing** → Produces test reports & decoupling validation.

Each phase must complete its outputs before the next phase begins.

## Coding Standards

### Separation of Concerns
- Domain layer: pure business logic, no framework dependencies.
- Application layer: orchestration, depends only on Domain.
- Infrastructure layer: external services, databases, APIs. Implements interfaces from Domain/Application.
- Presentation layer: UI only. Depends on Application, never on Infrastructure directly.

### General Rules
- All code must pass decoupling validation before merge.
- Every feature must include unit tests for business logic.
- All .md files and documentation must be written in English.
- User questions can be in any language; all responses must match the user's language.

## Skills

This project uses PovoAgent lifecycle and pattern skills. Invoke them with `@<skill-name>` or let the `povo` agent select the appropriate skill for each phase.

Available lifecycle skills: `analysis`, `design`, `implementation`, `testing`.

## Project Cache

`PROJECT_CACHE.md` is a living, semantic description of the project's current structure: what its areas contain and why they exist, how they relate, and their ownership, flows, contracts, boundaries, and constraints. Use it as an orientation map when available, then verify relevant facts against the current source. Do not mark it stale or request reassessment based on age. When a meaningful change alters the current structural model, revise the affected content in place; never append a change log, expiry metadata, or history.

`PROJECT_HISTORY.md` is a separate, optional timeline of notable events, decisions, and changes. Consult it only when historical context or prior decision rationale is relevant—not as a prerequisite for routine tasks. Append entries only for meaningful milestones or decisions. Use `templates/project-cache.md` and `templates/project-history.md` when generating these files.

## Memory

All corrections, lessons learned, and reusable knowledge must be recorded in the project memory file (`.github/project-memory.md`).
