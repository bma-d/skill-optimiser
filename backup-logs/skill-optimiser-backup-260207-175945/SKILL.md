---
name: skill-optimiser
description: compress SKILL.md tokens, indexify large skills, parallel sweep all skills
author: Claude Code
version: 3.3.0
date: 2026-02-07
tags: [meta, skills, optimisation]
---

# skill-optimiser

Compress format, never information.

## Playbook (in order, skip N/A)

| # | Transform | Rule |
|---|-----------|------|
| 1 | **Indexify** | >3 ops, >150 lines, sections never co-needed → router SKILL.md + `data/{op}.md`. Skip if single procedure <100 lines or already terse. data/ files self-contained; shared constants in SKILL.md only |
| 2 | Scripts | Procedure >5 commands → `scripts/`. SKILL.md calls script + handles result |
| 3 | Pseudocode | `"When X happens, do Y"` → `if X: Y` |
| 4 | Tables | Multiple conditions → dispatch table |
| 5 | Collapse | Find axiom deriving N rules. State axiom, delete rules |
| 6 | Kill filler | Delete: intro fluff, examples restating rules, "check it worked", constraint-restating notes, empty refs, headers for 1-line sections |
| 7 | Frontmatter | `description:` = keywords, not sentences |
| 8 | Inline | 1-2 line sections → merge as bullet into nearest section |

## Execution

Before any write: `scripts/backup.sh {skill_path}` → prints backup path. After: report path, ask "Delete backup?" — delete only on explicit yes.

### Single (`/skill-optimiser <name>`)
1. Backup → read all files → `wc -w` baseline
2. Decide indexify? Apply playbook 1-8
3. Write, bump version (major=restructure, minor=compress)
4. Report before/after wc + transforms + backup path

### All (`/skill-optimiser all`)
1. `find ~/.claude/skills .claude/skills -name SKILL.md -not -path '*/examples/*'`
2. Backup ALL targeted folders
3. Per skill → opus sub-agent (parallel, batch 3-4): apply playbook, write back, report name/wc/transforms. Never change scripts/
4. Summary table: `| skill | before | after | reduction | transforms |`

## Constraints

- Compress format, not information — never lose specificity
- Only modify SKILL.md and data/ — never scripts/
- Preserve frontmatter + trigger conditions in description
- Skip skills <50 lines and examples/ dirs
- data/ files self-contained; SKILL.md works standalone without data/
