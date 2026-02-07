---
name: skill-optimiser
description: compress SKILL.md tokens, indexify large skills, parallel sweep all skills
author: Claude Code
version: 3.7.0
date: 2026-02-07
tags: [meta, skills, optimisation]
---

# skill-optimiser

Axiom: compress format, never information.

## Playbook (in order, skip N/A)

Order matters: structure (1-2) before prose (3-4) before semantic (5-6) before cosmetic (7-8). Collapse can unlock Kill filler — never reverse.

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
1. Read all files → `wc -w` + `wc -c` baseline. Estimate tokens: `ceil(chars / 3.5)`
2. `sha256` content hash before
3. Apply playbook 1-8
4. `sha256` content hash after. if unchanged: report "already optimal", skip write
5. Write, bump version (`major`=restructure, `minor`=compress). if content changed but word reduction <3%: write but keep same version
6. Validate: re-read written file, verify section count ≥ original and table rows preserved. if broken: restore from backup, report error
7. Log to `~/.claude/.backup/optimiser-log.md`: `| date | skill | words before/after | tokens before/after |`
8. Report: before/after words+tokens, transforms applied, backup path

### All (`/skill-optimiser all`)
1. `find ~/.claude/skills .claude/skills -name SKILL.md -not -path '*/examples/*'`
2. Backup ALL targeted folders
3. Per skill → opus sub-agent (parallel, batch 3-4): apply playbook, write back. Never change scripts/
4. Per skill: validate + log (same as Single steps 4-7). On validation failure: restore that skill from backup, record error, **continue** remaining skills
5. Summary table: `| skill | words before/after | tokens before/after | reduction | transforms | status |`
6. If any failures: list failed skills + errors at end
