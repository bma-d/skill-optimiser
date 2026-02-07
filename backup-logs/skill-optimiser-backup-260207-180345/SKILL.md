---
name: skill-optimiser
description: compress SKILL.md tokens, indexify large skills, parallel sweep all skills
author: Claude Code
version: 3.6.0
date: 2026-02-07
tags: [meta, skills, optimisation]
---

# skill-optimiser

Axiom: compress format, never information.

## Playbook (in order, skip N/A)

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

- Only modify SKILL.md and data/. Skip skills <50 lines and examples/ dirs.

## Execution

Before any write: `scripts/backup.sh {skill_path}` → prints backup path. After: report path, ask "Delete backup?" — delete only on explicit yes.

### Single (`/skill-optimiser <name>`)
1. Read all files → `wc -w` baseline
2. Apply playbook 1-8
3. if reduction <3%: skip write, report "already optimal"
4. Write, bump version (`major`=restructure, `minor`=compress)
5. Validate: re-read written file, verify section count ≥ original and table rows preserved. if broken: restore from backup, report error
6. Log to `~/.claude/.backup/optimiser-log.md`: `| date | skill | before | after |`
7. Report: before/after wc, transforms applied, backup path

### All (`/skill-optimiser all`)
1. `find ~/.claude/skills .claude/skills -name SKILL.md -not -path '*/examples/*'`
2. Backup ALL targeted folders
3. Per skill → opus sub-agent (parallel, batch 3-4): apply playbook, write back. Never change scripts/
4. Per skill: validate + log (same as Single steps 3-6)
5. Summary table: `| skill | before | after | reduction | transforms |`
