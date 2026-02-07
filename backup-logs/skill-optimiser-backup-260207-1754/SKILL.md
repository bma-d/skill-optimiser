---
name: skill-optimiser
description: |
  Aggressively compress Claude Code SKILL.md files for minimum tokens without
  losing specificity. Two modes: (1) `/skill-optimiser <name>` targets one skill,
  (2) `/skill-optimiser all` sweeps every skill via parallel opus sub-agents.
  Indexifies large skills into router + data/ files for JIT context loading.
  Triggers: "optimise skills", "compress skills", "reduce skill tokens",
  "make skills smaller", "skill-optimiser".
author: Claude Code
version: 3.0.0
date: 2026-02-07
tags: [meta, skills, optimisation]
---

# skill-optimiser

Every SKILL.md token is injected on every invocation. Compress format, never information.

## Playbook (apply in order, skip N/A)

### 1. Indexify (most impactful)

Split multi-operation skills into router + `data/` files.

SKILL.md → thin router (arg dispatch + shared constraints + pointers).
Each `data/{op}.md` → self-contained procedure for one operation.

```
## Route
arg       → read data/{arg}.md, execute
commit|c  → data/commit.md
merge|m   → data/merge.md
<default> → data/overview.md
```

**Do indexify:** >3 distinct operations, >150 lines, sections never used together.
**Skip:** single procedure <100 lines, all sections always co-needed, already terse.
**Rules:** data/ files self-contained. Shared constants in SKILL.md only. Filenames = dispatch args.

### 2. Extract to Scripts

Procedure >5 command lines → `scripts/` dir. SKILL.md calls script + handles result.

### 3. Pseudocode Over Prose

`"When the script encounters conflicts, output JSON..."` → `if json.conflicts: resolve(json)`

### 4. Tables Over Paragraphs

Multiple conditions → dispatch table.

### 5. Collapse Redundancy

Find the axiom that derives N rules. State axiom, delete rules.

### 6. Kill Filler

Delete: "This skill helps you...", examples restating rules, "check it worked" sections, constraint-restating notes, empty refs, headers for 1-line sections.

### 7. Compress Frontmatter

`description:` = semantic matching keywords, not sentences.

### 8. Inline Short Sections

1-2 line sections → merge into nearest section as bullet.

## Backup

Mandatory before any write:
```
cp -r {skill_path} ~/.claude/.backup/{skill-name}-backup-$(date +%y%m%d-%H%M)
```
After optimisation: mention backup path, ask "Delete backup?" — only delete on explicit yes.

## Execution: Single (`/skill-optimiser <name>`)

```
1. Backup skill folder
2. Read all files in skill dir
3. wc -w SKILL.md (baseline)
4. Decide: indexify? Apply playbook 1-8
5. Write SKILL.md (+ data/*.md if indexified)
6. Bump version (major=restructure, minor=compress)
7. Report: before/after wc, transforms, backup path
8. Ask: "Delete backup?"
```

## Execution: All (`/skill-optimiser all`)

```
1. find ~/.claude/skills .claude/skills -name SKILL.md -not -path '*/examples/*'
2. Backup ALL targeted folders first
3. Per skill → opus sub-agent (parallel, batch 3-4):
   "Read {path}/. Apply playbook. Indexify if warranted. Write back.
    Report: name, before/after wc, transforms. Do NOT change scripts/."
4. Summary table: | skill | before | after | reduction | transforms |
5. Ask: "Delete all backups?"
```

## Constraints

- NEVER lose specificity — compress format, not information
- NEVER change scripts/ — only SKILL.md and data/
- Preserve frontmatter + trigger conditions in description
- Skip skills <50 lines and examples/ dirs
- data/ files self-contained; SKILL.md works standalone without data/ (graceful fallback)
