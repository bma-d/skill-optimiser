---
name: skill-optimiser
description: compress SKILL.md tokens, indexify large skills, parallel sweep all skills
author: Claude Code
version: 3.2.0
date: 2026-02-07
tags: [meta, skills, optimisation]
---

# skill-optimiser

Every SKILL.md token injected every invocation. Compress format, never information.

## Playbook (in order, skip N/A)

| # | Transform | Rule |
|---|-----------|------|
| 1 | **Indexify** | >3 ops, >150 lines, sections never co-needed → router SKILL.md + `data/{op}.md`. Skip if single procedure <100 lines or already terse. data/ files self-contained; shared constants in SKILL.md only |
| 2 | Extract to scripts | Procedure >5 commands → `scripts/`. SKILL.md calls script + handles result |
| 3 | Pseudocode > prose | `"When X happens, do Y"` → `if X: Y` |
| 4 | Tables > paragraphs | Multiple conditions → dispatch table |
| 5 | Collapse redundancy | Find axiom deriving N rules. State axiom, delete rules |
| 6 | Kill filler | Delete: intro fluff, examples restating rules, "check it worked", constraint-restating notes, empty refs, headers for 1-line sections |
| 7 | Compress frontmatter | `description:` = keywords, not sentences |
| 8 | Inline short sections | 1-2 line sections → merge as bullet into nearest section |

## Backup

Mandatory before any write: run `scripts/backup.sh {skill_path}` → prints backup path.
After optimisation: mention backup path, ask "Delete backup?" — only delete on explicit yes.

## Execution

### Single (`/skill-optimiser <name>`)
1. Backup → read all files → `wc -w` baseline
2. Decide indexify? Apply playbook 1-8
3. Write files, bump version (major=restructure, minor=compress)
4. Report before/after wc + transforms + backup path → ask "Delete backup?"

### All (`/skill-optimiser all`)
1. `find ~/.claude/skills .claude/skills -name SKILL.md -not -path '*/examples/*'`
2. Backup ALL targeted folders
3. Per skill → opus sub-agent (parallel, batch 3-4): apply playbook, write back, report name/wc/transforms. Never change scripts/
4. Summary table: `| skill | before | after | reduction | transforms |` → ask "Delete all backups?"

## Constraints

- NEVER lose specificity — compress format, not information
- NEVER change scripts/ — only SKILL.md and data/
- Preserve frontmatter + trigger conditions in description
- Skip skills <50 lines and examples/ dirs
- data/ files self-contained; SKILL.md works standalone without data/
