# my-ai-skills

Personal AI assistant skills for Claude Code, Codex CLI, and opencode.

Each skill lives in its own directory and is defined by a `SKILL.md` file. The
`install.sh` script symlinks every skill into the supported assistant skill
directories so the same local source can be shared across tools.

## Requirements

- macOS, Linux, or another Unix-like shell environment
- Bash
- Git, if you want to clone or update this repository

## Install

From the repository root, run:

```sh
./install.sh
```

This links all skills into:

- Claude Code: `~/.claude/skills`
- Codex CLI: `~/.codex/skills`
- opencode: `~/.config/opencode/skills`

The install is idempotent. Re-run it after adding, removing, renaming, or pulling
skills to refresh the symlinks and prune stale links created from this repo.

## Install for One Tool

Use one of these commands if you only want to link skills for a specific tool:

```sh
./install.sh claude
./install.sh codex
./install.sh opencode
```

## Custom Target Directories

Override the default target directories with environment variables:

```sh
CLAUDE_SKILLS_DIR=/path/to/claude/skills ./install.sh claude
CODEX_PROMPTS_DIR=/path/to/codex/skills ./install.sh codex
OPENCODE_SKILLS_DIR=/path/to/opencode/skills ./install.sh opencode
```

You can also use the variables with the default all-tool install:

```sh
CODEX_PROMPTS_DIR=/path/to/codex/skills ./install.sh
```

## Uninstall

Remove symlinks created from this repository:

```sh
./install.sh uninstall
```

This only removes symlinks that point back into this repo. Existing non-symlink
skill directories are left untouched.

## Available Skills

- `code-documentation-code-explain`: Explain complex code with clear narratives,
  diagrams, and step-by-step breakdowns.
- `code-documentation-doc-generate`: Generate maintainable code, API,
  architecture, and user documentation.
- `frontend-design`: Create distinctive, production-grade frontend interfaces.
- `frontend-dev-guidelines`: Apply opinionated React and TypeScript frontend
  standards.
- `frontend-developer`: Build React components, responsive layouts, and
  client-side state.
- `grill-me`: Stress-test a plan or design through focused questioning.
- `kaizen`: Improve code quality, refactor, and standardize processes.
- `prd-to-plan`: Convert a PRD into a phased tracer-bullet implementation plan.
- `software-architecture`: Analyze, design, and evolve software architecture.
- `tdd`: Build or fix behavior with a red-green-refactor workflow.
- `write-a-prd`: Create a PRD through interview, codebase exploration, and
  module design.

## Add a Skill

1. Create a new directory at the repository root.
2. Add a `SKILL.md` file inside it.
3. Give the skill a clear name, description, trigger guidance, and instructions.
4. Run `./install.sh` to link the new skill into your tools.

Example:

```text
my-new-skill/
`-- SKILL.md
```

## Update Skills

After changing local skill files, the symlinks continue to point at the same
directories, so most edits are available immediately. Re-run `./install.sh` when
you add, remove, or rename skill directories.

If this repo is managed with Git, update it with:

```sh
git pull
./install.sh
```
