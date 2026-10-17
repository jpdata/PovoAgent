# Framework AI Enhancement Phase

## Status

- Active since 2026-04-25.

## Purpose

- Track changes to the Framework core AI files in a consistent place.
- Make repository-wide AI behavior updates auditable across sessions.
- Keep implementation changes and their rationale discoverable for future maintenance.

## Scope

- Workspace instructions under `.github/`.
- Workspace agents under `.github/agents/`.
- Platform instructions under `platforms/`.
- Shared templates under `templates/`.
- Shared lifecycle skills under `skills/`.
- Pattern agents and skills under `dotnet/` and `flutter/`.
- Deploy scripts or related repository files that define or distribute Framework AI behavior.

## Rules

- Any upgrade or update to Framework core AI files must include documentation in `Docs/`.
- Documentation must be written in English.
- Each documentation entry should state what changed, why it changed, and which files were affected.
- Documentation should be created or updated in the same task as the code or instruction change.
- Dated entries below are a historical record of framework updates; the latest applicable entry defines current behavior.

## Documented Updates

### 2026-10-17 - Project cache redefined as current context; history separated

- Reframed `PROJECT_CACHE.md` as a living semantic explanation of the current project: component purpose, relationships, ownership, flows, boundaries, contracts, and active constraints. It is not a change log or exhaustive symbol inventory.
- Removed time-based expiration, freshness states, assessment IDs, and cache refresh logs. Meaningful structural changes rewrite affected current-state sections; elapsed time alone does not make a cache stale.
- Defined `PROJECT_HISTORY.md` as a separate, optional chronological record of notable events, decisions, and changes. It is created during scaffold and consulted only when historical context is relevant.
- Updated shared lifecycle skills, all five pattern scaffold skills, platform instructions, agent templates, assessment/change-intake/review prompts, and lifecycle/assessment documentation to use the distinct lifecycles consistently.
- Updated both deployment scripts to copy the cache and history schemas into each target project's `templates/` directory so deployed instructions can generate both files.
- Why: the previous cache design mixed current project context with change chronology, making its primary purpose unclear and imposing artificial freshness checks. Separating the files keeps the cache useful for understanding the present while preserving historical context independently.
- Affected files: `templates/project-cache.md`, `templates/project-history.md`, `skills/analysis/SKILL.md`, `skills/change-intake/SKILL.md`, `skills/design/SKILL.md`, `skills/specification/SKILL.md`, `skills/implementation/SKILL.md`, `skills/testing/SKILL.md`, `skills/review/SKILL.md`, all five `<pattern>-scaffold` skills, platform instructions, agent templates, VS Code prompts, `deploy.ps1`, `deploy.sh`, `Docs/project-cache-system.md`, `Docs/project-history.md`, `Docs/assessment-workflow.md`, `Docs/new-project-lifecycle.md`, `Docs/evolutionary-lifecycle.md`, `.github/project-memory.md`, `.github/copilot-memory.md`.

### 2026-09-19 - PovoAgent always analyzes and plans before execution

- Clarified that `PovoAgent` must always perform **Analyze** and **Plan** before executing any request, while retaining the execution capabilities available in `PovoDirect` after those steps.
- Preserved `PovoDirect` as the agent for immediate execution when the mandatory analysis and planning sequence is not desired.
- Updated the three `PovoAgent` templates for the default, Codex, and OpenCode platforms.
- Why: the main agent must consistently provide analysis and planning as its primary behavior while still supporting the direct execution workflow after that gate.
- Affected files: `templates/povo.agent.md`, `templates/codex/povo.agent.md`, `templates/opencode/povo.agent.md`, `Docs/framework-ai-enhancement-phase.md`.

### 2026-09-19 - Specification-first lifecycle alignment

- Added `Specification` as a mandatory phase between `Design` and `Scaffold` in the main PovoAgent lifecycle for the default, Codex, and OpenCode templates.
- Updated lifecycle gates so Implementation consumes approved `SPEC_<Feature>.md` documents, Testing covers their acceptance criteria, and Review validates spec conformance.
- Removed the Vertical Slice Architecture exception that allowed Design to move directly to Implementation.
- Updated existing-project modification guidance so behavior changes update or create a specification before implementation; contract or architecture changes add Design before Specification.
- Why: the framework already had a complete Specification skill and SDD documentation, but the main agent lifecycle and modification rules were not consistently enforcing them.
- Affected files: `templates/povo.agent.md`, `templates/codex/povo.agent.md`, `templates/opencode/povo.agent.md`, `skills/design/SKILL.md`, `skills/change-intake/SKILL.md`, `Docs/evolutionary-lifecycle.md`, `Docs/framework-ai-enhancement-phase.md`, `.github/project-memory.md`.

### 2026-09-10 - Project Cache generated for new projects at Scaffold

- Fixed: `PROJECT_CACHE.md` was only generated by `analysis` Mode 2 (Existing Project Assessment), so new projects never produced a cache.
- Added a **"Generate Initial Project Cache"** final step to all five scaffold skills (`flutter-scaffold`, `react-scaffold`, `angular-scaffold`, `dotnet-scaffold`, `astro-scaffold`) — the cache is now created at the end of the Scaffold phase, the earliest point where the project structure exists.
- Added an **"Update Project Cache"** step to `skills/implementation/SKILL.md`, `skills/testing/SKILL.md`, and `skills/review/SKILL.md` so subsequent phases keep the cache fresh (refresh log + symbol index + file index).
- Added a **"Mode 1 — Project Cache"** note to `skills/analysis/SKILL.md` clarifying that new-project caches are generated at Scaffold, not during Analysis.
- Updated agent templates (`templates/povo.agent.md`, `templates/povo-direct.agent.md`, `templates/codex/povo.agent.md`, `templates/codex/povo-direct.agent.md`, `templates/opencode/povo.agent.md`, `templates/opencode/povo-direct.agent.md`) — the Cache Lifecycle table and the New Project workflow now generate the initial cache after Scaffold.
- Updated `Docs/project-cache-system.md` and `Docs/new-project-lifecycle.md` to reflect the new creation point.
- Why: new projects never reached the Assessment phase, so the cache that all skills rely on to avoid redundant scans was never created. Generating it at Scaffold makes it available from the first Implementation task onward.
- Affected files: `flutter/skills/flutter-scaffold/SKILL.md`, `react/skills/react-scaffold/SKILL.md`, `angular/skills/angular-scaffold/SKILL.md`, `dotnet/skills/dotnet-scaffold/SKILL.md`, `astro/skills/astro-scaffold/SKILL.md`, `skills/implementation/SKILL.md`, `skills/testing/SKILL.md`, `skills/review/SKILL.md`, `skills/analysis/SKILL.md`, `templates/povo.agent.md`, `templates/povo-direct.agent.md`, `templates/codex/povo.agent.md`, `templates/codex/povo-direct.agent.md`, `templates/opencode/povo.agent.md`, `templates/opencode/povo-direct.agent.md`, `Docs/project-cache-system.md`, `Docs/new-project-lifecycle.md`, `Docs/framework-ai-enhancement-phase.md`, `VERSION`, `.github/project-memory.md`.

### 2026-08-22 - Flutter Dart Frog backend sub-option integrated

- Created `flutter/skills/flutter-dart-frog/SKILL.md` — Dart Frog as a second **opt-in backend sub-option** of the Flutter pattern (lightweight Dart REST API), alongside Serverpod. Covers prerequisites, CLI install, sibling-project layout (`<name>_app/` + `<name>_api/`), local run commands, three backend structure options (idiomatic Dart Frog, Clean Architecture, Vertical Slice Architecture), routes (`onRequest`, dynamic `[id].dart`), requests/responses, middleware + DI (`provider<T>` / `context.read<T>()`), client integration into the Flutter data layer, and testing with `package:test` + `mocktail`.
- Updated `flutter/conventions.md` — generalized the backend section to **"Backend (Dart single-language)"**, presenting Serverpod and Dart Frog as mutually exclusive alternatives, and added two Dart Frog rows to the Common Packages table.
- Updated `flutter/skills/flutter-scaffold/SKILL.md`, `flutter/skills/flutter-feature/SKILL.md`, `flutter/skills/flutter-spec/SKILL.md`, `flutter/skills/flutter-testing/SKILL.md` — route through the Dart Frog pattern when that backend option is enabled.
- Updated `flutter/agents/flutter-architect.agent.md`, `flutter/agents/flutter-developer.agent.md`, `flutter/agents/flutter-reviewer.agent.md` — Dart Frog backend design, route/middleware implementation, and review checks respectively.
- Updated `skills/kickoff/SKILL.md` — backend question now lists Dart Frog alongside Serverpod.
- Updated `Docs/flutter-serverpod-pattern.md` — conventions section references the unified "Backend (Dart single-language)" section.
- Created `Docs/flutter-dart-frog-pattern.md` — full documentation of the pattern and integration.
- Why: Serverpod covers full-stack Dart with codegen/ORM, but many projects only need a lightweight REST API. Dart Frog fills that gap — a minimal, file-system-routed backend on `shelf` with hot reload, middleware, and DI — still 100% Dart. Per user request, the backend structure is a user choice between idiomatic Dart Frog, Clean Architecture, and Vertical Slice Architecture.
- Affected files: `flutter/skills/flutter-dart-frog/SKILL.md`, `flutter/conventions.md`, `flutter/skills/flutter-scaffold/SKILL.md`, `flutter/skills/flutter-feature/SKILL.md`, `flutter/skills/flutter-spec/SKILL.md`, `flutter/skills/flutter-testing/SKILL.md`, `flutter/agents/flutter-architect.agent.md`, `flutter/agents/flutter-developer.agent.md`, `flutter/agents/flutter-reviewer.agent.md`, `skills/kickoff/SKILL.md`, `Docs/flutter-serverpod-pattern.md`, `Docs/flutter-dart-frog-pattern.md`, `Docs/framework-ai-enhancement-phase.md`, `VERSION`, `.github/project-memory.md`.

### 2026-08-22 - Flutter Serverpod backend sub-option integrated

- Created `flutter/skills/flutter-serverpod/SKILL.md` — Serverpod as an **opt-in backend sub-option** of the Flutter pattern, enabling a single-language (Dart) full-stack environment. Covers prerequisites, CLI install, `serverpod create` workspace layout (`_server`, `_client`, `_flutter`), local run commands, three backend structure options (idiomatic Serverpod, Clean Architecture, Vertical Slice Architecture), models (`.spy.yaml`), endpoints, migrations, generated-client integration into the Flutter data layer, and Serverpod testing.
- Updated `flutter/conventions.md` — added a "Backend (Serverpod)" section (single language, workspace layout, three backend structures, client integration rules, codegen commands, decoupling rules) and four Serverpod rows in the Common Packages table.
- Updated `flutter/skills/flutter-scaffold/SKILL.md`, `flutter/skills/flutter-feature/SKILL.md`, `flutter/skills/flutter-spec/SKILL.md`, `flutter/skills/flutter-testing/SKILL.md` — route through the Serverpod pattern when the backend option is enabled.
- Updated `flutter/agents/flutter-architect.agent.md`, `flutter/agents/flutter-developer.agent.md`, `flutter/agents/flutter-reviewer.agent.md` — backend design, endpoint/model implementation, and Serverpod review checks respectively.
- Updated `skills/kickoff/SKILL.md` — backend question (Serverpod vs external API vs none) added when Flutter is selected.
- Created `Docs/flutter-serverpod-pattern.md` — full documentation of the pattern and integration.
- Why: the Flutter pattern previously assumed an external backend (`http`/`dio`). Serverpod lets Flutter be full-stack in a single language (Dart) with generated client code, eliminating hand-written serialization and language context-switching. Per user request, the backend structure is a user choice between idiomatic Serverpod, Clean Architecture, and Vertical Slice Architecture.
- Affected files: `flutter/skills/flutter-serverpod/SKILL.md`, `flutter/conventions.md`, `flutter/skills/flutter-scaffold/SKILL.md`, `flutter/skills/flutter-feature/SKILL.md`, `flutter/skills/flutter-spec/SKILL.md`, `flutter/skills/flutter-testing/SKILL.md`, `flutter/agents/flutter-architect.agent.md`, `flutter/agents/flutter-developer.agent.md`, `flutter/agents/flutter-reviewer.agent.md`, `skills/kickoff/SKILL.md`, `Docs/flutter-serverpod-pattern.md`, `Docs/framework-ai-enhancement-phase.md`, `VERSION`, `.github/project-memory.md`.

### 2026-08-15 - Flutter Riverpod ViewModel Pattern integrated

- Created `flutter/skills/flutter-riverpod-viewmodel/SKILL.md` — the default state-management + DI pattern for Flutter: Riverpod 3.x + Codegen. Covers dependency set, core rules, DI (repository + use-case providers), the seven ViewModel variants (AsyncNotifier, Notifier, immutable state-class, FutureProvider family, StreamProvider family, combined providers, manual Notifier), generated provider naming, UI consumption, file organization, ViewModel checklist, Riverpod 2.x→3.x migration table, and a Bloc/Cubit disabled-by-default section.
- Updated `flutter/conventions.md` — State Management rewritten: Riverpod 3.x + Codegen as the single state-management + DI mechanism, Bloc/Cubit as a **disabled-by-default sub-option**, legacy-provider ban, and updated packages table.
- Updated `flutter/agents/flutter-developer.agent.md` — Riverpod 3.x codegen examples (`Ref` unified, `AsyncNotifier`, `AsyncValue`); typed refs flagged as 2.x style; legacy-provider ban; `ProviderContainer.test()`; updated checklist.
- Updated `flutter/agents/flutter-reviewer.agent.md` — 11 Riverpod 3.x checks (no legacy providers, no external state writes, no typed refs, no widget refs in Notifiers, no Riverpod+Bloc mixing).
- Updated `flutter/agents/flutter-architect.agent.md` — state management default is Riverpod 3.x + Codegen following the skill.
- Updated `flutter/skills/flutter-spec/SKILL.md`, `flutter/skills/flutter-testing/SKILL.md`, `flutter/skills/flutter-feature/SKILL.md`, `flutter/skills/flutter-scaffold/SKILL.md` — Riverpod path is default; BLoC/Cubit moved to disabled-by-default sub-option; scaffold no longer asks for state management (Riverpod is default) and uses `ProviderScope` in `main.dart` for DI.
- Created `Docs/flutter-riverpod-viewmodel-pattern.md` — full documentation of the pattern and integration.
- Why: the Flutter pattern already named Riverpod as default but was inconsistent — code examples used 2.x syntax, `flutter-spec` was entirely BLoC-centric, and `flutter-scaffold` offered all state-management choices as equals. This makes Riverpod 3.x the unambiguous default and Bloc/Cubit an explicitly enabled sub-option, per user request.
- Affected files: `flutter/skills/flutter-riverpod-viewmodel/SKILL.md`, `flutter/conventions.md`, `flutter/agents/flutter-developer.agent.md`, `flutter/agents/flutter-reviewer.agent.md`, `flutter/agents/flutter-architect.agent.md`, `flutter/skills/flutter-spec/SKILL.md`, `flutter/skills/flutter-testing/SKILL.md`, `flutter/skills/flutter-feature/SKILL.md`, `flutter/skills/flutter-scaffold/SKILL.md`, `Docs/flutter-riverpod-viewmodel-pattern.md`, `Docs/framework-ai-enhancement-phase.md`, `VERSION`, `.github/project-memory.md`.

### 2026-08-01 - Deploy scripts: deploy all *.agent.md files

- Fixed `deploy.ps1` and `deploy.sh` to deploy **all** `*.agent.md` files from the template source directory, not just `povo.agent.md`.
- Step 2 (Agent template): now uses `Get-ChildItem -Filter "*.agent.md"` (PS) / `*.agent.md` glob (bash) to discover and copy all agent files in the source directory.
- Step 6b (Copilot Chat agents): same discovery and copy logic for `.github/agents/`.
- `.gitignore` generation: updated to list all discovered `*.agent.md` files instead of hardcoding `povo.agent.md` only.
- Why: after creating the `povo-direct.agent.md` companion agent, deploy didn't include it because the scripts hardcoded `povo.agent.md` as a single file. This fix makes agent deployment future-proof — any new `*.agent.md` file in the template directory is automatically deployed.
- Affected files: `deploy.ps1`, `deploy.sh`, `VERSION`.

### 2026-08-01 - PovoDirect agent: legacy direct-execution mode

- Created **PovoDirect** — a companion agent that preserves the legacy direct-execution behavior (no mandatory Analyze → Plan → Interview sequence).
- Created `templates/povo-direct.agent.md`, `templates/codex/povo-direct.agent.md`, `templates/opencode/povo-direct.agent.md`.
- Each is identical to its `povo.agent.md` counterpart except: (a) no "Default Operating Procedure" section, (b) agent name is `PovoDirect`, (c) description flags it as direct-mode.
- Use cases: quick tasks, follow-ups, or situations where the user already knows exactly what to do and doesn't need procedural analysis.
- Why: the mandatory Analyze → Plan → Interview → Execute procedure added in the previous enhancement is valuable for complex work but can be unnecessarily slow for trivial or well-understood tasks. PovoDirect gives users the option to bypass it.
- Affected files: `templates/povo-direct.agent.md`, `templates/codex/povo-direct.agent.md`, `templates/opencode/povo-direct.agent.md`, `Docs/framework-ai-enhancement-phase.md`, `.github/copilot-memory.md`, `VERSION`.

### 2026-08-01 - Default Operating Procedure: Analyze → Plan → Interview → Execute

- Added **Default Operating Procedure** to all PovoAgent agent templates and platform instruction files.
- The procedure enforces a mandatory sequence for every request: **Analyze** (understand the request and gather context), **Plan** (outline approach and get user confirmation), **Interview** (ask clarifying questions when ambiguous), **Execute** (only after previous steps are complete).
- Updated `templates/povo.agent.md`, `templates/codex/povo.agent.md`, `templates/opencode/povo.agent.md` with the new "Default Operating Procedure" section.
- Updated all five platform instruction files: `platforms/opencode/AGENTS.md`, `platforms/codex/CODEX.md`, `platforms/claude/CLAUDE.md`, `platforms/copilot/.github/copilot-instructions.md`, `platforms/gemini/.gemini/styleguide.md`.
- Updated `Docs/framework-ai-enhancement-phase.md` and `.github/copilot-memory.md` to document this enhancement.
- Why: users previously had to explicitly request "analyze, plan, and interview me if needed" for every prompt. This encodes the Analyze → Plan → Interview → Execute sequence as PovoAgent's default behavior, ensuring the agent never skips understanding the request, never implements without a confirmed plan, and never guesses when requirements are ambiguous.
- Affected files: `templates/povo.agent.md`, `templates/codex/povo.agent.md`, `templates/opencode/povo.agent.md`, `platforms/opencode/AGENTS.md`, `platforms/codex/CODEX.md`, `platforms/claude/CLAUDE.md`, `platforms/copilot/.github/copilot-instructions.md`, `platforms/gemini/.gemini/styleguide.md`, `Docs/framework-ai-enhancement-phase.md`, `.github/copilot-memory.md`, `VERSION`.

### 2026-06-05 - OpenCode MCP config schema migration

- Updated `platforms/opencode/opencode.json` MCP server entries from legacy format to current OpenCode schema.
- Replaced `command` string + `args` array with a single `command` array for local MCP servers.
- Replaced `env` with `environment` for the GitHub MCP server.
- Added `enabled: true` to each MCP server entry.
- Why: prevent `ConfigInvalidError` startup failures (`Expected array, got "npx"`) in projects generated from this template.
- Affected files: `platforms/opencode/opencode.json`, `Docs/framework-ai-enhancement-phase.md`.

### 2026-06-16 - Evolutionary lifecycle support added

- Added `skills/change-intake/SKILL.md`: guided intake conversation for work on existing projects (features, modifications, bug fixes, refactors). Routes to appropriate lightweight workflow.
- Added `templates/change-request.md`: template for feature, modification, and refactor change requests.
- Added `templates/bug-report.md`: template for bug reports with diagnosis, fix strategy, and verification.
- Added `Docs/evolutionary-lifecycle.md`: documents the four lightweight workflows (Feature 4-phase, Modification 3-phase, Bug Fix 4-phase, Refactor 4-phase) with Mermaid diagrams, phase tables, and comparison to the new-project lifecycle.
- Updated `templates/povo.agent.md` and `templates/opencode/povo.agent.md`: `change-intake` added to lifecycle skills; "Existing Project" workflow updated to start with `change-intake` and route by change type.
- Updated `.github/copilot-memory.md` with new evolutionary lifecycle conventions.
- Why: the framework was strong for greenfield (new projects) but lacked a structured entry point and lightweight workflows for brownfield work (evolutionary features, corrections, refactors on existing projects).
- Affected files: `skills/change-intake/SKILL.md`, `templates/change-request.md`, `templates/bug-report.md`, `Docs/evolutionary-lifecycle.md`, `Docs/framework-ai-enhancement-phase.md`, `templates/povo.agent.md`, `templates/opencode/povo.agent.md`, `.github/copilot-memory.md`.

### 2026-06-20 - Assessment Workflow added to Evolutionary Lifecycle

- Added **"Assessment"** as a new change type in `skills/change-intake/SKILL.md`, alongside Feature, Modification, Bug Fix, and Refactor. Produces `ASSESSMENT_REPORT.md`.
- Extended `skills/analysis/SKILL.md` into **two modes**: Mode 1 (New Project Analysis, original behavior) and **Mode 2 (Existing Project Assessment)**. Mode 2 performs a systematic audit across 7 steps: Confirm Scope → Gather Context → Architecture Assessment → Technical Assessment → Flow Assessment → Prioritize & Produce Report → Generate Change Requests.
- Created `templates/assessment-report.md` — template with Executive Summary, Health Summary (1-5 rating per dimension), Architecture/Technical/Flow Findings tables (severity, category, location, finding, recommendation), Prioritized Recommendations (Critical/High/Medium/Low), and Generated Change Requests table.
- Added **Workflow E — Assessment** to `Docs/evolutionary-lifecycle.md` with updated Mermaid diagram (WF5 subgraph), phase table (3 phases + optional CRs), assessment dimensions table, severity levels table, and updated Comparison and Documents Produced tables.
- Created `Docs/assessment-workflow.md` — comprehensive documentation including workflow diagram, phase breakdown, assessment dimensions in detail (what to check per dimension), severity classification with examples, from-findings-to-execution flow, example conversation, cross-platform/pattern notes, and relationship to other skills.
- Assessment routes: Change Intake (Assessment) → Analysis (Mode 2) → Review Validation → Generate CRs (optional) → Execution per CR.
- Severity levels: **Critical** (security/data loss/architecture blocks → fix now + generate CR), **High** (significant debt/bottleneck/SOLID → current cycle + generate CR), **Medium** (localized code quality → next cycle, optional CR), **Low** (minor improvement → document, no CR).
- Why: the framework had structured entry points for specific changes (features, modifications, bug fixes, refactors) but lacked a holistic audit capability for discovering what should change. The Assessment workflow fills this gap with a divergent-then-convergent methodology.
- Affected files: `skills/change-intake/SKILL.md`, `skills/analysis/SKILL.md`, `templates/assessment-report.md`, `Docs/evolutionary-lifecycle.md`, `Docs/assessment-workflow.md`.

### 2026-06-20 - Project Cache (PROJECT_CACHE.md) mechanism added

- Created `templates/project-cache.md` — structured, machine-readable snapshot template with 7 sections: Metadata, Architecture Map (CA layers or VSA slices + contracts + dependency graph + shared kernel), Domain Map (aggregate roots, domain services, business rules summary), File Index (config, entry points, key directories with file counts, test files), Key Decisions & Constraints, and Cache Refresh Log.
- Updated `skills/analysis/SKILL.md` Mode 2 with **Step 2 (Gather Context)**: reads `PROJECT_CACHE.md` first if it exists and is fresh, using it as the primary source for architecture map, domain map, and file index.
- Updated `skills/analysis/SKILL.md` Mode 2 with **Step 8 (Generate/Update Project Cache)**: new step that produces or updates `PROJECT_CACHE.md` after the Assessment Report is approved. Populates all sections per architecture style. Sets stale date (Last Updated + 30 days). Records assessment ID for traceability. Cache freshness: Fresh ≤30 days (all skills skip redundant scans); Stale >30 days (warn user, suggest re-assessment); Invalidated (fall back to full scan).
- Updated `skills/analysis/SKILL.md` Mode 2 Outputs and Acceptance Criteria to include `PROJECT_CACHE.md`.
- Updated `skills/change-intake/SKILL.md` **Pre-Intake Check**: reads `PROJECT_CACHE.md` in priority order. If fresh, uses as primary context source. If stale, asks user about re-assessment. Updated When to Use and Relationship to Other Skills sections.
- Updated `Docs/assessment-workflow.md` with **Phase 4 (Generate/Update Project Cache)**, a new **Project Cache Lifecycle** section (Mermaid decision flow diagram, cache generation triggers table, cache freshness rules table, impact comparison table: ~8-12 tool calls without cache → ~1-2 with cache), and updated Artifacts Produced and Relationship to Other Skills tables.
- Updated `Docs/evolutionary-lifecycle.md` Documents Produced table with `PROJECT_CACHE.md` entry.
- Why: every skill interacting with an existing project was re-reading documents and re-exploring directory structures on each invocation, consuming ~8-12 tool calls just for context gathering. The cache provides a structured, authoritative snapshot that all skills can read in ~1-2 tool calls, significantly reducing context consumption and improving response speed.
- Affected files: `templates/project-cache.md`, `skills/analysis/SKILL.md`, `skills/change-intake/SKILL.md`, `Docs/assessment-workflow.md`, `Docs/evolutionary-lifecycle.md`, `VERSION`.

### 2026-06-20 - Git hooks deploy option added to deploy scripts

- Added `-GitHooks` (`-gh`) switch to `deploy.ps1` and `-g` flag to `deploy.sh` to optionally deploy the pre-commit auto-version-bump hook to the target project.
- Both scripts prompt the user in interactive mode ("Deploy git hooks (pre-commit auto-version-bump)? (y/N)") when the flag is not provided.
- New step [7/7] copies `hooks/pre-commit` to `$Target/.git/hooks/pre-commit`. On Linux/macOS, makes it executable with `chmod +x`. Displays [DEPLOYED] confirmation.
- Updated `README.md` with: repository structure (hooks/ folder), deploy examples with `-GitHooks` / `-g`, Git Hooks section explaining auto-version-bump behavior, updated deploy process list (step 7).
- Why: the framework already included a pre-commit hook for self-versioning, but target projects had no way to get it. This closes the gap by deploying the hook as an optional step during project setup.
- Affected files: `deploy.ps1`, `deploy.sh`, `README.md`, `Docs/framework-ai-enhancement-phase.md`.

### 2026-07-02 - Project Cache System upgrade: Symbol Index, Import/Export Map, and full lifecycle integration

- Enhanced `templates/project-cache.md` with new **Symbol Index** section (Classes/Types, Services/Providers, Contracts/Interfaces, Route/Endpoint Index) to eliminate grep-based symbol location across the codebase — agents can now find any symbol in one cache read instead of 5–15 grep calls.
- Enhanced `templates/project-cache.md` with new **Import/Export Map** section documenting package-level and cross-module dependencies.
- Added staleness summary header to `templates/project-cache.md` for instant freshness detection without scanning the metadata table.
- Updated `templates/povo.agent.md` with dedicated **Project Cache** section defining lifecycle (Creation → Read → Update → Refresh → Stale detection), freshness rules (Fresh/Stale/Missing), and incremental update rules after significant changes.
- Added cache reading as **Step 0** in both New Project and Existing Project workflows in `templates/povo.agent.md`.
- Added **Pre-Step — Read Project Cache** to all lifecycle skills that interact with existing projects: `design`, `implementation`, `testing`, `review`, `specification`. Each skill now reads the cache first before scanning the codebase.
- Updated all four platform instruction files (`copilot`, `claude`, `gemini`, `opencode`) with a **Project Cache** section explaining the cache lifecycle and usage rules.
- Updated `platforms/opencode/opencode.json` to include `PROJECT_CACHE.md` in the instructions list, making it available to OpenCode agents as context.
- Created `Docs/project-cache-system.md` — comprehensive documentation covering the full cache system, architecture diagram, lifecycle, freshness rules, impact analysis, migration guide, and design decisions.
- Updated `.github/copilot-memory.md` with the Project Cache System entry.
- Why: The initial cache (2026-06-20) was limited to architecture assessment. This upgrade turns the cache into a universal context source that every skill reads as a pre-step, reducing codebase scanning from 5–15 tool calls per interaction to 1–2. The Symbol Index alone eliminates grepping for every class, interface, service, and route the agent needs to locate.
- Affected files: `templates/project-cache.md`, `templates/povo.agent.md`, `skills/analysis/SKILL.md`, `skills/change-intake/SKILL.md`, `skills/design/SKILL.md`, `skills/implementation/SKILL.md`, `skills/testing/SKILL.md`, `skills/review/SKILL.md`, `skills/specification/SKILL.md`, `platforms/copilot/.github/copilot-instructions.md`, `platforms/claude/CLAUDE.md`, `platforms/gemini/.gemini/styleguide.md`, `platforms/opencode/AGENTS.md`, `platforms/opencode/opencode.json`, `Docs/project-cache-system.md`, `Docs/framework-ai-enhancement-phase.md`, `.github/copilot-memory.md`.

### 2026-07-18 - Flutter MSIX Installer skill added

- Created `flutter/skills/flutter-msix-installer/SKILL.md` — pattern-specific skill for creating self-contained MSIX installers for Flutter Windows apps. Covers prerequisites, msix_config setup, build & packaging, DLL verification, beta distribution with certificate, storage path guidance, and sign-off checklist.
- Created `Docs/flutter-msix-installer.md` — documentation for the new skill.
- Why: Flutter Windows desktop projects require MSIX packaging for distribution outside the Microsoft Store. The framework was missing a dedicated skill for this process, and without it developers had to research the procedure manually. The skill was ported from the NpGmao project where it was battle-tested for real-world Windows distribution.
- Affected files: `flutter/skills/flutter-msix-installer/SKILL.md`, `Docs/flutter-msix-installer.md`, `VERSION`.

### 2026-04-25 - Enhancement phase introduced

- Added enhancement-phase rules to `.github/copilot-instructions.md`.
- Updated `.github/agents/project-wide.agent.md` to require `Docs/` updates when Framework core AI files change.
- Updated `.github/copilot-memory.md` with the durable repository rule.
- Created this document to establish the phase and its documentation policy.

### 2026-07-22 - OpenAI Codex platform pattern added

- Added `codex` as a new first-class AI platform (OpenAI Codex), alongside Copilot, Gemini, Claude, and OpenCode.
- Created `platforms/codex/CODEX.md` — project instructions for Codex at the project root.
- Created `templates/codex/povo.agent.md` — agent template for Codex with YAML frontmatter.
- Updated `deploy.ps1` with codex entry in `$PlatformConfig` (`.codex\agents`, `.codex\skills`).
- Updated `deploy.sh` with codex support in `get_agents_dir()`, `get_skills_dir()`, and help text.
- Updated `README.md` with Codex in platforms table, repository structure, and deploy examples.
- Created `Docs/codex-pattern.md` — platform documentation.
- Why: OpenAI Codex is a widely used AI coding assistant. Adding native platform support extends the PovoAgent framework to projects that use Codex as their primary AI tool, following the same pattern established by Claude (`CLAUDE.md`) and other platforms.
- Affected files: `platforms/codex/CODEX.md`, `templates/codex/povo.agent.md`, `deploy.ps1`, `deploy.sh`, `README.md`, `Docs/codex-pattern.md`, `Docs/framework-ai-enhancement-phase.md`.

### 2026-07-22 - Copilot Chat integration option added to deploy scripts

- Added `-CopilotChat` (`-ch`) switch to `deploy.ps1` and `-c` flag to `deploy.sh` to optionally deploy Copilot Chat infrastructure alongside any primary platform.
- Created `templates/vscode/settings.json` — minimal VS Code settings enabling prompt files and instruction file locations for Copilot Chat.
- Created `templates/vscode/prompts/` with lifecycle prompt files: `kickoff.prompt.md`, `change-intake.prompt.md`, `assessment.prompt.md`, `review.prompt.md`, `testing.prompt.md`.
- New deploy step [6/8] in both scripts: deploys `.github/copilot-instructions.md`, `.github/agents/`, `.github/skills/`, `.github/prompts/`, and `.vscode/settings.json` when `-CopilotChat` / `-c` is set.
- Behavior: If primary platform is already copilot, the flag is a no-op (Copilot Chat already included); otherwise, Copilot Chat files are deployed alongside the primary platform files (e.g., `.codex/` and `.github/` coexist).
- Updated `.gitignore` generation to include both platform-specific and Copilot Chat entries.
- Renumbered steps: git hooks step moved from [7/7] to [8/8]; gitignore step moved from [6/7] to [7/8].
- Updated `README.md` with new "Copilot Chat Integration (Optional)" section, deploy examples, and updated deploy process step list.
- Updated both deploy scripts' help text and summary to mention Copilot Chat.
- Created `Docs/copilot-chat-deploy.md` — comprehensive documentation covering feature overview, deployment scenarios, file structure, coexistence with primary platforms, Copilot Chat files (settings, instructions, agents, prompts), interactive deployment, and next steps.
- Why: Developers use multiple AI tools in their workflow. This feature enables projects to use Codex, Claude, or another platform as primary development AI, while also leveraging Copilot Chat in VS Code for interactive chat workflows, without platform conflicts.
- Affected files: `deploy.ps1`, `deploy.sh`, `templates/vscode/settings.json`, `templates/vscode/prompts/*.prompt.md`, `README.md`, `Docs/copilot-chat-deploy.md`, `Docs/framework-ai-enhancement-phase.md`.
