---
name: skill-optimiser
description: compress SKILL.md tokens, indexify large skills, parallel sweep all skills
author: Claude Code
version: 3.12.0
date: 2026-02-07
tags: [meta, skills, optimisation]
---

# skill-optimiser

Axiom: compress format, never information.

## Playbook (in order, skip N/A)

Apply structure (1-2) → prose (3-4) → semantic (5-6) → cosmetic (7-8). Only modify SKILL.md and data/. Skip skills <50 lines and examples/ dirs.

| # | Transform | Rule |
|---|-----------|------|
| 1 | **Indexify** | >3 ops, >150 lines, sections never co-needed → router SKILL.md + `data/{op}.md`. Skip if <100 lines. data/ files self-contained; shared constants in SKILL.md only |
| 2 | Scripts | Procedure >5 commands → `scripts/`. SKILL.md calls script + handles result |
| 3 | Pseudocode | `"When X happens, do Y"` → `if X: Y` |
| 4 | Tables | Multiple conditions → dispatch table |
| 5 | Collapse | Find axiom deriving N rules → state axiom, delete rules |
| 6 | Kill filler | Delete: intro fluff, examples restating rules, "check it worked", constraint-restating notes, empty refs, headers for 1-line sections |
| 7 | Frontmatter | `description:` = keywords, not sentences |
| 8 | Inline | 1-2 line sections → merge as bullet into nearest section |

## Execution

### Pre-flight
- `find {skill_path} -name '*.md' -o -name '*.sh' | sort | xargs cat | sha256` → compare `{skill_path}/.last-optimiser-hash`. if match: "already optimal", exit
- `scripts/backup.sh {skill_path}` → save path. After all work: report, ask "Delete backup?"—only on explicit yes

### Post-write (shared)
1. Recompute folder hash (same method as pre-flight). if unchanged: skip write
2. Write. Version: `major`=restructure, `minor`=compress. if <3% reduction: keep version
3. Validate: count headings + table rows before/after. if either decreased → broken → `rm -rf {skill_path}/data` if indexify created it, restore backup, ask "Restore? [Y/n]"
4. Write `sha256` → `{skill_path}/.last-optimiser-hash`
5. Log `~/.claude/.backup/optimiser-log.md`: `| date | skill | words before/after | chars before/after | hash |`
6. Report: before/after words+chars, transforms applied, backup path

### Single (`/skill-optimiser <name>`)
Read all files → `wc -w` + `wc -c` baseline → pre-flight → playbook 1-8 → post-write

### All (`/skill-optimiser all [--parallel N]`)
1. `find ~/.claude/skills .claude/skills -name SKILL.md -not -path '*/examples/*'`
2. Backup ALL targeted folders
3. Per skill → opus sub-agent (parallel, max N, default 3): baseline `wc -w`+`wc -c`, apply playbook, write back. Never change scripts/
4. Per skill: post-write. On failure: cleanup indexify data, restore backup. Ask "Restore {skill}? [Y/n]", record error, **continue**
5. Summary: `| skill | words before/after | chars before/after | reduction | transforms | status |`
6. if failures: list failed skills + errors at end
