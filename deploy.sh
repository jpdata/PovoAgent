#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────────────────
# PovoAgent Deploy Script
#
# Deploys the AI framework (platform instructions, lifecycle skills, and
# technology pattern) into a target project.
#
# Usage:
#   ./deploy.sh -p copilot -t flutter -d /path/to/project
#   ./deploy.sh                  # interactive mode
#   ./deploy.sh -p copilot -t flutter -d /path/to/project -f   # force overwrite
#   ./deploy.sh -p copilot -t flutter -d /path/to/project -g   # deploy git hooks
# ──────────────────────────────────────────────────────────────────────────────

set -euo pipefail

# ── Resolve script root ─────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLATFORMS_DIR="$SCRIPT_DIR/platforms"
TEMPLATES_DIR="$SCRIPT_DIR/templates"
SKILLS_DIR="$SCRIPT_DIR/skills"

# ── Defaults ─────────────────────────────────────────────────────────────────
PLATFORM=""
PATTERN=""
TARGET=""
FORCE=false
GIT_HOOKS=false
COPILOT_CHAT=false

# ── Parse arguments ──────────────────────────────────────────────────────────
while getopts "p:t:d:fgch" opt; do
    case $opt in
        p) PLATFORM="$OPTARG" ;;
        t) PATTERN="$OPTARG" ;;
        d) TARGET="$OPTARG" ;;
        f) FORCE=true ;;
        g) GIT_HOOKS=true ;;
        c) COPILOT_CHAT=true ;;
        h)
            echo "Usage: $0 [-p platform] [-t pattern[,pattern2,...]] [-d target] [-f] [-g] [-c]"
            echo "  -p  AI platform: copilot | gemini | claude | opencode | codex"
            echo "  -t  Technology pattern(s): flutter | dotnet | angular | react | astro"
            echo "      Accepts comma-separated values: -t flutter,dotnet"
            echo "  -d  Target project path"
            echo "  -f  Force overwrite existing files"
            echo "  -g  Deploy git hooks (pre-commit auto-version-bump)"
            echo "  -c  Also configure VS Code Copilot Chat (instructions, agents, skills, prompts, settings)"
            echo "      No additional effect when the platform is already copilot"
            exit 0
            ;;
        *) echo "Unknown option. Use -h for help." >&2; exit 1 ;;
    esac
done

# ── Colors ───────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
GRAY='\033[0;90m'
WHITE='\033[1;37m'
NC='\033[0m'

# ── Discovery ────────────────────────────────────────────────────────────────
get_platforms() {
    find "$PLATFORMS_DIR" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort
}

get_patterns() {
    find "$SCRIPT_DIR" -mindepth 1 -maxdepth 1 -type d \
        ! -name "platforms" ! -name "skills" ! -name ".git" \
        ! -name ".github" ! -name ".gemini" ! -name "node_modules" \
        -exec sh -c 'test -f "$1/conventions.md" && basename "$1"' _ {} \; | sort
}

# ── Interactive selection ────────────────────────────────────────────────────
select_option() {
    local prompt="$1"
    shift
    local options=("$@")
    echo ""
    echo -e "${CYAN}${prompt}${NC}"
    for i in "${!options[@]}"; do
        echo "  [$((i + 1))] ${options[$i]}"
    done
    while true; do
        read -rp "Select (1-${#options[@]}): " choice
        if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#options[@]} )); then
            echo "${options[$((choice - 1))]}"
            return
        fi
        echo -e "  ${YELLOW}Invalid selection, try again.${NC}"
    done
}

select_multiple() {
    local prompt="$1"
    shift
    local options=("$@")
    echo ""
    echo -e "${CYAN}${prompt}${NC}"
    for i in "${!options[@]}"; do
        echo "  [$((i + 1))] ${options[$i]}"
    done
    echo -e "  ${GRAY}Enter one or more numbers separated by commas (e.g. 1,3)${NC}"
    while true; do
        read -rp "Select: " choice
        local result=()
        local valid=true
        IFS=',' read -ra parts <<< "$choice"
        for part in "${parts[@]}"; do
            part="${part// /}"
            if [[ "$part" =~ ^[0-9]+$ ]] && (( part >= 1 && part <= ${#options[@]} )); then
                result+=("${options[$((part - 1))]}")
            else
                valid=false
                break
            fi
        done
        if [[ "$valid" == true ]] && [[ ${#result[@]} -gt 0 ]]; then
            printf '%s\n' "${result[@]}"
            return
        fi
        echo -e "  ${YELLOW}Invalid selection, try again.${NC}"
    done
}

mapfile -t AVAILABLE_PLATFORMS < <(get_platforms)
mapfile -t AVAILABLE_PATTERNS  < <(get_patterns)

if [[ -z "$PLATFORM" ]]; then
    PLATFORM=$(select_option "Select AI platform:" "${AVAILABLE_PLATFORMS[@]}")
fi
if [[ -z "$PATTERN" ]]; then
    mapfile -t selected_patterns < <(select_multiple "Select technology pattern(s):" "${AVAILABLE_PATTERNS[@]}")
    PATTERN=$(IFS=','; echo "${selected_patterns[*]}")
fi
if [[ -z "$TARGET" ]]; then
    echo ""
    read -rp "Target project path: " TARGET
fi

if [[ "$COPILOT_CHAT" != true ]]; then
    read -rp $'\nEnable Copilot Chat for VS Code? (y/N): ' copilot_chat_choice
    if [[ "$copilot_chat_choice" =~ ^[Yy]$ ]]; then
        COPILOT_CHAT=true
    fi
fi

if [[ "$GIT_HOOKS" != true ]]; then
    read -rp $'\nDeploy git hooks (pre-commit auto-version-bump)? (y/N): ' hooks_choice
    if [[ "$hooks_choice" =~ ^[Yy]$ ]]; then
        GIT_HOOKS=true
    fi
fi

# ── Validation ───────────────────────────────────────────────────────────────
PLATFORM=$(echo "$PLATFORM" | tr '[:upper:]' '[:lower:]')
PATTERN=$(echo "$PATTERN" | tr '[:upper:]' '[:lower:]')
IFS=',' read -ra PATTERNS <<< "$PATTERN"
for i in "${!PATTERNS[@]}"; do
    PATTERNS[$i]="${PATTERNS[$i]// /}"
done

FILTERED_PATTERNS=()
for pat in "${PATTERNS[@]}"; do
    [[ -n "$pat" ]] && FILTERED_PATTERNS+=("$pat")
done
PATTERNS=("${FILTERED_PATTERNS[@]}")

if [[ ${#PATTERNS[@]} -eq 0 ]]; then
    echo "Error: No valid pattern was provided. Use -t with one or more values such as 'flutter' or 'flutter,dotnet'." >&2
    exit 1
fi

if [[ ! " ${AVAILABLE_PLATFORMS[*]} " =~ " ${PLATFORM} " ]]; then
    echo "Error: Unknown platform '$PLATFORM'. Available: ${AVAILABLE_PLATFORMS[*]}" >&2
    exit 1
fi
for pat in "${PATTERNS[@]}"; do
    if [[ ! " ${AVAILABLE_PATTERNS[*]} " =~ " ${pat} " ]]; then
        echo "Error: Unknown pattern '$pat'. Available: ${AVAILABLE_PATTERNS[*]}" >&2
        exit 1
    fi
done
if [[ ! -d "$TARGET" ]]; then
    echo "Error: Target path does not exist: $TARGET" >&2
    exit 1
fi

# ── Deploy helpers ───────────────────────────────────────────────────────────
TOTAL_FILES=0

copy_tree_safe() {
    local source="$1"
    local destination="$2"
    local label="$3"
    local exclude="${4:-}"
    local count=0

    if [[ ! -d "$source" ]]; then
        echo -e "  ${GRAY}[SKIP] ${label} — source not found: ${source}${NC}"
        return
    fi

    local find_args=("$source" -type f)
    if [[ -n "$exclude" ]]; then
        find_args+=(-not -name "$exclude")
    fi
    find_args+=(-print0)

    while IFS= read -r -d '' file; do
        local rel_path="${file#"$source"/}"
        local dest_file="$destination/$rel_path"
        local dest_dir
        dest_dir="$(dirname "$dest_file")"

        if [[ -f "$dest_file" ]] && [[ "$FORCE" != true ]]; then
            echo -e "  ${YELLOW}[EXISTS] ${rel_path} — use -f to overwrite${NC}"
            continue
        fi

        mkdir -p "$dest_dir"
        cp "$file" "$dest_file"
        count=$((count + 1))
    done < <(find "${find_args[@]}")

    TOTAL_FILES=$((TOTAL_FILES + count))
}

# ── Platform-specific deploy targets ────────────────────────────────────────
get_agents_dir() {
    case "$1" in
        copilot)  echo ".github/agents" ;;
        gemini)   echo ".gemini/agents" ;;
        claude)   echo ".claude/agents" ;;
        opencode) echo ".opencode/agents" ;;
        codex)    echo ".codex/agents" ;;
    esac
}

get_skills_dir() {
    case "$1" in
        copilot)  echo ".github/skills" ;;
        gemini)   echo ".gemini/skills" ;;
        claude)   echo ".claude/skills" ;;
        opencode) echo ".opencode/skills" ;;
        codex)    echo ".codex/skills" ;;
    esac
}

AGENTS_DIR=$(get_agents_dir "$PLATFORM")
SKILLS_TARGET_DIR=$(get_skills_dir "$PLATFORM")

# ── Execute deploy ───────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  PovoAgent Deploy${NC}"
echo -e "${WHITE}  Platform : ${PLATFORM}${NC}"
echo -e "${WHITE}  Patterns : $(IFS=', '; echo "${PATTERNS[*]}")${NC}"
echo -e "${WHITE}  Target   : ${TARGET}${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════${NC}"
echo ""

# 1. Platform instructions template
echo -e "${CYAN}[1/8] Platform instructions (${PLATFORM})...${NC}"
PLATFORM_SOURCE="$PLATFORMS_DIR/$PLATFORM"

if [[ "$PLATFORM" == "opencode" ]]; then
    # Copy everything EXCEPT opencode.json to let the Go Provider extension handle models
    copy_tree_safe "$PLATFORM_SOURCE" "$TARGET" "Platform template" "opencode.json"

    echo ""
    read -rp "Deploy opencode.json (MCP server config)? Use only if you don't have a provider configured (y/N): " deploy_config
    if [[ "$deploy_config" =~ ^[Yy]$ ]]; then
        CONFIG_SOURCE="$PLATFORM_SOURCE/opencode.json"
        CONFIG_DEST="$TARGET/opencode.json"
        if [[ -f "$CONFIG_DEST" ]] && [[ "$FORCE" != true ]]; then
            echo -e "  ${YELLOW}[EXISTS] opencode.json — use -f to overwrite${NC}"
        else
            cp "$CONFIG_SOURCE" "$CONFIG_DEST"
            TOTAL_FILES=$((TOTAL_FILES + 1))
            echo -e "  ${GREEN}[OK] opencode.json deployed${NC}"
        fi
    else
        echo -e "  ${GRAY}[SKIP] opencode.json — using extension provider for models${NC}"
    fi
else
    copy_tree_safe "$PLATFORM_SOURCE" "$TARGET" "Platform template"
fi

# 2. Agent template
echo -e "${CYAN}[2/8] Agent template...${NC}"
PLATFORM_AGENT_SOURCE_DIR="$TEMPLATES_DIR/$PLATFORM"
if [[ -d "$PLATFORM_AGENT_SOURCE_DIR" ]] && compgen -G "$PLATFORM_AGENT_SOURCE_DIR/*.agent.md" > /dev/null; then
    AGENT_SOURCE_DIR="$PLATFORM_AGENT_SOURCE_DIR"
else
    AGENT_SOURCE_DIR="$TEMPLATES_DIR"
fi
if compgen -G "$AGENT_SOURCE_DIR/*.agent.md" > /dev/null; then
    AGENT_DEST_DIR="$TARGET/$AGENTS_DIR"
    mkdir -p "$AGENT_DEST_DIR"
    for agent_file in "$AGENT_SOURCE_DIR"/*.agent.md; do
        [[ -f "$agent_file" ]] || continue
        agent_name="$(basename "$agent_file")"
        AGENT_DEST="$AGENT_DEST_DIR/$agent_name"
        if [[ -f "$AGENT_DEST" ]] && [[ "$FORCE" != true ]]; then
            echo -e "  ${YELLOW}[EXISTS] $agent_name - use -f to overwrite${NC}"
        else
            cp "$agent_file" "$AGENT_DEST"
            TOTAL_FILES=$((TOTAL_FILES + 1))
        fi
    done
fi

# 3. Lifecycle skills (generic)
echo -e "${CYAN}[3/8] Lifecycle skills and project schemas...${NC}"
copy_tree_safe "$SKILLS_DIR" "$TARGET/$SKILLS_TARGET_DIR" "Lifecycle skills"
mkdir -p "$TARGET/templates"
for template_name in "project-cache.md" "project-history.md"; do
    template_source="$TEMPLATES_DIR/$template_name"
    template_dest="$TARGET/templates/$template_name"
    if [[ -f "$template_dest" ]] && [[ "$FORCE" != true ]]; then
        echo -e "  ${YELLOW}[EXISTS] templates/$template_name — use -f to overwrite${NC}"
    else
        cp "$template_source" "$template_dest"
        TOTAL_FILES=$((TOTAL_FILES + 1))
        echo -e "  ${GREEN}[OK] templates/$template_name deployed${NC}"
    fi
done

# 4. Pattern conventions
MULTI_PATTERN=false
[[ ${#PATTERNS[@]} -gt 1 ]] && MULTI_PATTERN=true
echo -e "${CYAN}[4/8] Pattern conventions ($(IFS=', '; echo "${PATTERNS[*]}"))...${NC}"
for pat in "${PATTERNS[@]}"; do
    PATTERN_DIR="$SCRIPT_DIR/$pat"
    CONVENTIONS_SOURCE="$PATTERN_DIR/conventions.md"
    if [[ "$MULTI_PATTERN" == true ]]; then
        CONVENTIONS_NAME="conventions-${pat}.md"
    else
        CONVENTIONS_NAME="conventions.md"
    fi
    if [[ -f "$CONVENTIONS_SOURCE" ]]; then
        CONVENTIONS_DEST="$TARGET/$CONVENTIONS_NAME"
        if [[ -f "$CONVENTIONS_DEST" ]] && [[ "$FORCE" != true ]]; then
            echo -e "  ${YELLOW}[EXISTS] ${CONVENTIONS_NAME} — use -f to overwrite${NC}"
        else
            cp "$CONVENTIONS_SOURCE" "$CONVENTIONS_DEST"
            TOTAL_FILES=$((TOTAL_FILES + 1))
        fi
    else
        echo -e "  ${GRAY}[SKIP] ${CONVENTIONS_NAME} not found${NC}"
    fi
done

# 5. Pattern agents & skills
echo -e "${CYAN}[5/8] Pattern agents & skills ($(IFS=', '; echo "${PATTERNS[*]}"))...${NC}"
for pat in "${PATTERNS[@]}"; do
    PATTERN_DIR="$SCRIPT_DIR/$pat"
    copy_tree_safe "$PATTERN_DIR/agents" "$TARGET/$AGENTS_DIR" "Pattern agents ($pat)"
    copy_tree_safe "$PATTERN_DIR/skills" "$TARGET/$SKILLS_TARGET_DIR" "Pattern skills ($pat)"
done

# 6. Copilot Chat for VS Code (optional)
echo -e "${CYAN}[6/8] Copilot Chat (VS Code) configuration...${NC}"
COPILOT_CHAT_DEPLOYED=false
if [[ "$COPILOT_CHAT" == true ]]; then
    if [[ "$PLATFORM" == "copilot" ]]; then
        echo -e "  ${GRAY}[SKIP] Platform is already copilot — Copilot Chat is configured by the platform template.${NC}"
    else
        COPILOT_SOURCE="$PLATFORMS_DIR/copilot"
        CC_AGENTS_DIR="$TARGET/.github/agents"
        CC_SKILLS_DIR="$TARGET/.github/skills"

        # 6a. Copilot instructions template
        copy_tree_safe "$COPILOT_SOURCE" "$TARGET" "Copilot Chat instructions"

        # 6b. Agent templates for Copilot Chat
        if compgen -G "$TEMPLATES_DIR/*.agent.md" > /dev/null; then
            mkdir -p "$CC_AGENTS_DIR"
            for cc_agent_file in "$TEMPLATES_DIR"/*.agent.md; do
                [[ -f "$cc_agent_file" ]] || continue
                cc_agent_name="$(basename "$cc_agent_file")"
                CC_AGENT_DEST="$CC_AGENTS_DIR/$cc_agent_name"
                if [[ -f "$CC_AGENT_DEST" ]] && [[ "$FORCE" != true ]]; then
                    echo -e "  ${YELLOW}[EXISTS] .github/agents/$cc_agent_name — use -f to overwrite${NC}"
                else
                    cp "$cc_agent_file" "$CC_AGENT_DEST"
                    TOTAL_FILES=$((TOTAL_FILES + 1))
                fi
            done
        fi

        # 6c. Lifecycle skills for Copilot Chat
        copy_tree_safe "$SKILLS_DIR" "$CC_SKILLS_DIR" "Copilot Chat lifecycle skills"

        # 6d. Pattern agents and skills for Copilot Chat
        for pat in "${PATTERNS[@]}"; do
            PATTERN_DIR="$SCRIPT_DIR/$pat"
            copy_tree_safe "$PATTERN_DIR/agents" "$CC_AGENTS_DIR" "Copilot Chat agents ($pat)"
            copy_tree_safe "$PATTERN_DIR/skills" "$CC_SKILLS_DIR" "Copilot Chat skills ($pat)"
        done

        # 6e. Prompts for Copilot Chat
        copy_tree_safe "$TEMPLATES_DIR/vscode/prompts" "$TARGET/.github/prompts" "Copilot Chat prompts"

        # 6f. VS Code settings
        VSCODE_SOURCE="$TEMPLATES_DIR/vscode/settings.json"
        VSCODE_DEST="$TARGET/.vscode/settings.json"
        if [[ -f "$VSCODE_SOURCE" ]]; then
            if [[ -f "$VSCODE_DEST" ]] && [[ "$FORCE" != true ]]; then
                echo -e "  ${YELLOW}[EXISTS] .vscode/settings.json — use -f to overwrite${NC}"
            else
                mkdir -p "$TARGET/.vscode"
                cp "$VSCODE_SOURCE" "$VSCODE_DEST"
                TOTAL_FILES=$((TOTAL_FILES + 1))
                echo -e "  ${GREEN}[OK] .vscode/settings.json deployed${NC}"
            fi
        fi
        COPILOT_CHAT_DEPLOYED=true
    fi
else
    echo -e "  ${GRAY}[SKIP] Copilot Chat not selected (use -c to enable)${NC}"
fi

# 7. Update .gitignore
echo -e "${CYAN}[7/8] Updating .gitignore...${NC}"

if [[ ! -d "$TARGET/.git" ]]; then
    echo -e "  ${YELLOW}[WARN] No git repository detected at '$TARGET'.${NC}"
    echo -e "  ${YELLOW}       Run 'git init' first so .gitignore takes effect.${NC}"
fi

# Collect deployed paths relative to target
IGNORE_ENTRIES=()

# Platform template files
if [[ -d "$PLATFORM_SOURCE" ]]; then
    while IFS= read -r -d '' file; do
        rel="${file#"$PLATFORM_SOURCE"/}"
        IGNORE_ENTRIES+=("/$rel")
    done < <(find "$PLATFORM_SOURCE" -type f -print0)
fi

# Main agents (all *.agent.md files deployed)
AGENT_IGNORE_DIR="$TEMPLATES_DIR/$PLATFORM"
if [[ -d "$AGENT_IGNORE_DIR" ]] && compgen -G "$AGENT_IGNORE_DIR/*.agent.md" > /dev/null; then
    for af in "$AGENT_IGNORE_DIR"/*.agent.md; do
        [[ -f "$af" ]] || continue
        IGNORE_ENTRIES+=("/$AGENTS_DIR/$(basename "$af")")
    done
else
    for af in "$TEMPLATES_DIR"/*.agent.md; do
        [[ -f "$af" ]] || continue
        IGNORE_ENTRIES+=("/$AGENTS_DIR/$(basename "$af")")
    done
fi

# Lifecycle skills (as directories)
if [[ -d "$SKILLS_DIR" ]]; then
    while IFS= read -r -d '' dir; do
        dirname="$(basename "$dir")"
        IGNORE_ENTRIES+=("/$SKILLS_TARGET_DIR/$dirname/")
    done < <(find "$SKILLS_DIR" -mindepth 1 -maxdepth 1 -type d -print0)
fi

# Conventions
for pat in "${PATTERNS[@]}"; do
    if [[ "$MULTI_PATTERN" == true ]]; then
        IGNORE_ENTRIES+=("/conventions-${pat}.md")
    else
        IGNORE_ENTRIES+=("/conventions.md")
    fi
done

# Project context schemas
IGNORE_ENTRIES+=("/templates/project-cache.md")
IGNORE_ENTRIES+=("/templates/project-history.md")

# Pattern agents and skills
for pat in "${PATTERNS[@]}"; do
    PATTERN_DIR="$SCRIPT_DIR/$pat"
    PATTERN_AGENTS_DIR="$PATTERN_DIR/agents"
    if [[ -d "$PATTERN_AGENTS_DIR" ]]; then
        while IFS= read -r -d '' file; do
            rel="${file#"$PATTERN_AGENTS_DIR"/}"
            IGNORE_ENTRIES+=("/$AGENTS_DIR/$rel")
        done < <(find "$PATTERN_AGENTS_DIR" -type f -print0)
    fi
    PATTERN_SKILLS_DIR="$PATTERN_DIR/skills"
    if [[ -d "$PATTERN_SKILLS_DIR" ]]; then
        while IFS= read -r -d '' dir; do
            dirname="$(basename "$dir")"
            IGNORE_ENTRIES+=("/$SKILLS_TARGET_DIR/$dirname/")
        done < <(find "$PATTERN_SKILLS_DIR" -mindepth 1 -maxdepth 1 -type d -print0)
    fi
done

# Copilot Chat (VS Code) deployed files
if [[ "$COPILOT_CHAT_DEPLOYED" == true ]]; then
    IGNORE_ENTRIES+=("/.github/copilot-instructions.md")
    if compgen -G "$TEMPLATES_DIR/*.agent.md" > /dev/null; then
        for ccaf in "$TEMPLATES_DIR"/*.agent.md; do
            [[ -f "$ccaf" ]] || continue
            IGNORE_ENTRIES+=("/.github/agents/$(basename "$ccaf")")
        done
    fi
    if [[ -d "$SKILLS_DIR" ]]; then
        while IFS= read -r -d '' dir; do
            dirname="$(basename "$dir")"
            IGNORE_ENTRIES+=("/.github/skills/$dirname/")
        done < <(find "$SKILLS_DIR" -mindepth 1 -maxdepth 1 -type d -print0)
    fi
    for pat in "${PATTERNS[@]}"; do
        PATTERN_DIR="$SCRIPT_DIR/$pat"
        PATTERN_AGENTS_DIR="$PATTERN_DIR/agents"
        if [[ -d "$PATTERN_AGENTS_DIR" ]]; then
            while IFS= read -r -d '' file; do
                rel="${file#"$PATTERN_AGENTS_DIR"/}"
                IGNORE_ENTRIES+=("/.github/agents/$rel")
            done < <(find "$PATTERN_AGENTS_DIR" -type f -print0)
        fi
        PATTERN_SKILLS_DIR="$PATTERN_DIR/skills"
        if [[ -d "$PATTERN_SKILLS_DIR" ]]; then
            while IFS= read -r -d '' dir; do
                dirname="$(basename "$dir")"
                IGNORE_ENTRIES+=("/.github/skills/$dirname/")
            done < <(find "$PATTERN_SKILLS_DIR" -mindepth 1 -maxdepth 1 -type d -print0)
        fi
    done
    IGNORE_ENTRIES+=("/.github/prompts/")
    IGNORE_ENTRIES+=("/.vscode/settings.json")
fi

# Sort and deduplicate
mapfile -t IGNORE_ENTRIES < <(printf '%s\n' "${IGNORE_ENTRIES[@]}" | sort -u)

# Write to .gitignore with markers
GITIGNORE_PATH="$TARGET/.gitignore"
MARKER_BEGIN="# -- PovoAgent BEGIN --"
MARKER_END="# -- PovoAgent END --"

# Build new block
NEW_BLOCK="$MARKER_BEGIN"
for entry in "${IGNORE_ENTRIES[@]}"; do
    NEW_BLOCK="$NEW_BLOCK"$'\n'"$entry"
done
NEW_BLOCK="$NEW_BLOCK"$'\n'"$MARKER_END"

if [[ -f "$GITIGNORE_PATH" ]]; then
    if grep -qF "$MARKER_BEGIN" "$GITIGNORE_PATH"; then
        # Replace existing block
        tmpfile=$(mktemp)
        awk -v begin="$MARKER_BEGIN" -v end="$MARKER_END" -v block="$NEW_BLOCK" '
            $0 == begin { print block; skip=1; next }
            $0 == end { skip=0; next }
            !skip { print }
        ' "$GITIGNORE_PATH" > "$tmpfile"
        mv "$tmpfile" "$GITIGNORE_PATH"
        echo -e "  ${WHITE}[UPDATED] .gitignore (PovoAgent section replaced)${NC}"
    else
        # Append new block
        printf '\n%s\n' "$NEW_BLOCK" >> "$GITIGNORE_PATH"
        echo -e "  ${WHITE}[UPDATED] .gitignore (PovoAgent section added)${NC}"
    fi
else
    printf '%s\n' "$NEW_BLOCK" > "$GITIGNORE_PATH"
    echo -e "  ${WHITE}[CREATED] .gitignore${NC}"
fi

# 8. Git hooks (optional)
echo -e "${CYAN}[8/8] Git hooks...${NC}"
HOOKS_SOURCE="$SCRIPT_DIR/hooks"

# Flutter pattern gets a Flutter-specific hook that syncs VERSION → pubspec.yaml
HAS_FLUTTER=false
for pat in "${PATTERNS[@]}"; do
    [[ "$pat" == "flutter" ]] && HAS_FLUTTER=true
done
HOOK_NAME="pre-commit"
[[ "$HAS_FLUTTER" == true ]] && HOOK_NAME="pre-commit-flutter"
HOOK_SOURCE="$HOOKS_SOURCE/$HOOK_NAME"

if [[ "$GIT_HOOKS" == true ]]; then
    if [[ -f "$HOOK_SOURCE" ]]; then
        HOOKS_DEST_DIR="$TARGET/.git/hooks"
        PRE_COMMIT_DEST="$HOOKS_DEST_DIR/pre-commit"

        if [[ ! -d "$HOOKS_DEST_DIR" ]]; then
            mkdir -p "$HOOKS_DEST_DIR"
        fi

        if [[ -f "$PRE_COMMIT_DEST" ]] && [[ "$FORCE" != true ]]; then
            echo -e "  ${YELLOW}[EXISTS] pre-commit — use -f to overwrite${NC}"
        else
            cp "$HOOK_SOURCE" "$PRE_COMMIT_DEST"
            chmod +x "$PRE_COMMIT_DEST" 2>/dev/null || true
            TOTAL_FILES=$((TOTAL_FILES + 1))
            if [[ "$HAS_FLUTTER" == true ]]; then
                echo -e "  ${WHITE}[DEPLOYED] Flutter pre-commit hook (bumps VERSION + pubspec.yaml on commit)${NC}"
            else
                echo -e "  ${WHITE}[DEPLOYED] pre-commit hook (auto-version-bump on commit)${NC}"
            fi
        fi
    else
        echo -e "  ${GRAY}[SKIP] ${HOOK_NAME} not found in framework${NC}"
    fi
else
    echo -e "  ${GRAY}[SKIP] Git hooks not selected (use -g to enable)${NC}"
fi

# ── Summary ──────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  Deploy complete — ${TOTAL_FILES} file(s) copied.${NC}"
if [[ "$COPILOT_CHAT_DEPLOYED" == true ]]; then
    echo -e "${WHITE}  Copilot Chat: deployed (.github/ + .vscode/settings.json)${NC}"
fi
if [[ "$GIT_HOOKS" == true ]] && [[ -f "$TARGET/.git/hooks/pre-commit" ]]; then
    if [[ "$HAS_FLUTTER" == true ]]; then
        echo -e "${WHITE}  Git hooks  : deployed (.git/hooks/pre-commit) — Flutter (VERSION + pubspec.yaml)${NC}"
    else
        echo -e "${WHITE}  Git hooks  : deployed (.git/hooks/pre-commit) — generic (VERSION only)${NC}"
    fi
fi
echo -e "${GREEN}═══════════════════════════════════════════════════${NC}"
echo ""
