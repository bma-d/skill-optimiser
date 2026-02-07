---
name: skill-optimiser
description: compress SKILL.md tokens, indexify large skills, parallel sweep all skills
author: Claude Code
version: 3.16.0
date: 2026-02-07
tags: [meta, skills, optimisation]
---

# skill-optimiser

Axiom: compress format, never information.

## Playbook (in order, skip N/A)

Apply structure (1-2) → prose (3-4) → semantic (5-6) → cosmetic (7-8). Only modify SKILL.md and data/. Skip skills <50 lines and examples/ dirs.

| # | Transform | Rule |
|---|-----------|------|
| 1 | **Indexify** | >3 ops, >150 lines, sections never co-needed → router SKILL.md + `data/{op}.md`. Skip if <100 lines. data/ self-contained; shared constants in SKILL.md only |
| 2 | Scripts | Procedure >5 commands → `scripts/`. SKILL.md calls script + handles result |
| 3 | Pseudocode | `"When X happens, do Y"` → `if X: Y` |
| 4 | Tables | Multiple conditions → dispatch table |
| 5 | Collapse | Find axiom deriving N rules → state axiom, delete rules |
| 6 | Kill filler | Delete: intro fluff, restating examples, "check it worked", constraint-restating notes, empty refs, headers for 1-line sections |
| 7 | Frontmatter | `description:` = keywords, not sentences |
| 8 | Inline | 1-2 line sections → merge as bullet into nearest section |

## Execution

### Pre-flight
- Hash: `find {skill_path} \( -name '*.md' -not -name '.last-optimiser-hash' -o -name '*.sh' \) -print0 | sort -z | xargs -0 cat | shasum -a 256 | awk '{print $1}'` → compare `{skill_path}/.last-optimiser-hash`. if match and no `--force`: "already optimal", exit. `--force`: skip hash match, rerun all transforms
- if `--dry-run`: report planned transforms + unified diff preview, skip all writes
- `scripts/backup.sh {skill_path}` → save path

### Post-playbook
- Diff output against backup. if identical: report "no changes, all transforms skipped", skip post-write, exit

### Post-write
1. Recompute hash → if unchanged: skip write
2. Write file. Version bump: `major`=restructure, `minor`=compress. <3% reduction: keep version
3. Validate: count headings + table rows before/after. if table rows decreased → restore backup, cleanup indexify data if created, ask "Restore? [Y/n]". Heading decrease OK if Inline (#8) was applied
4. Write hash → `{skill_path}/.last-optimiser-hash`
5. Log `~/.claude/.backup/optimiser-log.md`: `| date | skill | words before/after | chars before/after | hash |`
6. Report: before/after words+chars, transforms applied, backup path. Ask "Delete backup?"—only on explicit yes

### Modes

**Single** (`/skill-optimiser <name> [--force]`): read all files → `wc -w`+`wc -c` baseline → pre-flight → playbook 1-8 → post-playbook → post-write

**All** (`/skill-optimiser all [--parallel N] [--dry-run] [--force] [--model <model>]`):
1. `find ~/.claude/skills .claude/skills -name SKILL.md -not -path '*/examples/*'`
2. Backup all targeted folders
3. Per skill → sub-agent (model: `--model` flag or most capable available; parallel, max N default 3): baseline `wc -w`+`wc -c`, apply playbook, write back. Never change scripts/
4. Per skill: post-write. On failure: restore backup, record error, **continue**
5. Summary: `| skill | words before/after | chars before/after | reduction | transforms | status |`
6. if failures: list failed skills + errors at end
