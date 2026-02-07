---
name: skill-optimiser
description: compress SKILL.md tokens, indexify large skills, parallel sweep all skills
author: Claude Code
version: 3.8.0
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

### Early exit
1. `sha256` content hash before
2. if skill was optimised previously and hash unchanged since last run: report "already optimal", skip backup/write entirely

### Backup
`scripts/backup.sh {skill_path}` → prints backup path. After all work: report path, ask "Delete backup?" — delete only on explicit yes.

### Shared post-write steps
1. `sha256` after. if unchanged from before: "already optimal", skip write
2. Write. Version bump: `major`=restructure, `minor`=compress. if word reduction <3%: keep same version
3. Validate: re-read file, diff extracted headings + table content between before/after — confirm no headings lost and no table rows dropped. if broken: ask "Restore from backup? [Y/n]", restore on yes, report error
4. Log `~/.claude/.backup/optimiser-log.md`: `| date | skill | words before/after | chars before/after |`
5. Report: before/after words+chars, transforms applied, backup path

### Single (`/skill-optimiser <name>`)
1. Read all files → `wc -w` + `wc -c` baseline
2. Run early exit check
3. Backup
4. Apply playbook 1-8
5. Run shared post-write steps

### All (`/skill-optimiser all`)
1. `find ~/.claude/skills .claude/skills -name SKILL.md -not -path '*/examples/*'`
2. Backup ALL targeted folders
3. Per skill → opus sub-agent (parallel, max concurrency 3): apply playbook, write back. Never change scripts/
4. Per skill: run shared post-write steps. On failure: ask "Restore {skill} from backup? [Y/n]", restore on yes, record error, **continue** remaining
5. Summary table: `| skill | words before/after | chars before/after | reduction | transforms | status |`
6. if any failures: list failed skills + errors at end
