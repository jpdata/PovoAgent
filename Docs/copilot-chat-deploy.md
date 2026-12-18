# Copilot Chat integration

Both [PowerShell](../deploy.ps1) and [Bash](../deploy.sh) install the same Copilot layout. Choose `-p copilot` directly or add `-CopilotChat` (PowerShell) / `-c` (Bash) to another platform. The extra flag is redundant for Copilot.

## Discovery and invocation

| Installed path | Purpose |
| --- | --- |
| `.github/copilot-instructions.md` | Repository guidance, not an agent profile. |
| `.github/agents/*.agent.md` | Select PovoAgent or PovoDirect. Each installed pattern adds an architect, developer and reviewer with explicit names matching their filename stems. |
| `.github/skills/<name>/SKILL.md` | On-demand workflows. YAML starts with a lowercase hyphenated name matching the directory and a description explaining when to use it. Keep supporting resources beside the skill, using relative links. |
| `.github/prompts/povo-*.prompt.md` | VS Code commands: `/povo-kickoff`, `/povo-change-intake`, `/povo-assessment`, `/povo-review`, `/povo-testing`. Each selects PovoAgent and links to its skill. |

The [Copilot template](../platforms/copilot/.github/) now owns prompts so primary deployments include them too. The prefix distinguishes prompt commands from skills. Shared agents come from [templates](../templates/), lifecycle skills from [skills](../skills/), and pattern agents and skills from each selected stack. Do not duplicate skills in alternative discovery roots. The [project cache](project-cache-system.md) remains project data, not a skill.

The analysis, design, implementation and testing entry points now use exact `SKILL.md` casing in Git for case-sensitive filesystems.

## Upgrading

Deploy into a clean directory and compare with your project before overwriting customized files. Without force, existing files are preserved. After merging local edits, retire old unprefixed framework prompts manually. Neither script writes VS Code settings anymore, even with force. Review any old prompt settings yourself; keep unrelated workspace preferences.

Deployment ignores generated Copilot files individually, not the entire prompts directory. For cloud or team use, explicitly version the required files. Open the project root in VS Code and check the agent picker and slash commands. If missing, inspect customization diagnostics and workspace discovery settings.

## Official references

- [GitHub agent profiles](https://docs.github.com/en/copilot/reference/custom-agents-configuration)
- [GitHub skill locations and metadata](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/create-skills)
- VS Code: [agents](https://code.visualstudio.com/docs/agent-customization/custom-agents), [skills](https://code.visualstudio.com/docs/agent-customization/agent-skills), [prompts](https://code.visualstudio.com/docs/agent-customization/prompt-files)

## Examples

### Scenario 1: Codex + Copilot Chat + Flutter + Git Hooks

```powershell
.\deploy.ps1 -Platform codex -Pattern flutter -Target C:\Projects\MyApp -CopilotChat -GitHooks
```

**Deploys:**
- Codex platform (`.codex/CODEX.md`, `.codex/agents/`, `.codex/skills/`)
- Flutter pattern (conventions, agents, skills)
- Copilot Chat infrastructure (`.github/`, prompts)
- Git hooks (`.git/hooks/pre-commit` for auto-versioning)

### Scenario 2: Claude + Copilot Chat + Angular

```bash
./deploy.sh -p claude -t angular -d /path/to/portal -c
```

**Deploys:**
- Claude platform (`.claude/CLAUDE.md`, `.claude/agents/`, `.claude/skills/`)
- Angular pattern
- Copilot Chat infrastructure

### Scenario 3: Multi-Pattern + Copilot Chat

```powershell
.\deploy.ps1 -Platform codex -Pattern "flutter,dotnet" -Target C:\Projects\Suite -CopilotChat
```

**Deploys:**
- Codex platform
- Flutter pattern (conventions-flutter.md, agents, skills)
- .NET pattern (conventions-dotnet.md, agents, skills)
- Copilot Chat infrastructure (shared across both patterns)
