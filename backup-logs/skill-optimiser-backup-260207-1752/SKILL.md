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
version: 2.1.0
date: 2026-02-07
tags: [meta, skills, optimisation]
---

# skill-optimiser — Compress Skills for Minimum Tokens

## Core Principle

Every token in a SKILL.md is injected into context on every invocation.
Wasted tokens = wasted money + displaced useful context.
**Be as concise as possible without losing specificity.**

## Modes

```
/skill-optimiser <name>   → optimise one skill (inline)
/skill-optimiser all      → sweep all skills via parallel opus sub-agents
```

## Optimisation Playbook

Apply transforms in order. Skip if N/A.

### 1. Indexify (most impactful — do first)

**If a skill handles multiple distinct operations, split it into a router + data files.**

SKILL.md becomes a thin index with ONLY:
- Arg dispatch / routing logic
- Shared constraints (2-3 lines max)
- Pointers to `data/<operation>.md` files

Each `data/<operation>.md` contains the full procedure for that operation ONLY.
The agent reads SKILL.md (cheap), then reads ONLY the relevant data file (targeted).

```
BEFORE: monolithic SKILL.md (500 lines covering 8 operations)
AFTER:
  SKILL.md        (40 lines — routing table + constraints)
  data/commit.md  (procedure for committing)
  data/merge.md   (procedure for merging)
  data/rebase.md  (procedure for rebasing)
  ...
```

**SKILL.md routing pattern:**

```
## Route
arg       → read data/file.md, execute
commit|c  → data/commit.md
merge|m   → data/merge.md
<default> → data/overview.md
```

**When to indexify:**
- Skill has >3 distinct operations/modes
- Skill is >150 lines
- Skill has sections that are never used together

**When NOT to indexify:**
- Skill is a single coherent procedure (<100 lines)
- All sections are always needed together
- Skill is already terse pseudocode

**data/ file rules:**
- Each file is self-contained (can be executed without reading other data files)
- Shared constants/paths go in SKILL.md (the router), not duplicated in data files
- File names match the dispatch arg: `/skill foo` → reads `data/foo.md`

### 2. Extract to Scripts

Procedure >5 lines of commands → `scripts/` dir.
SKILL.md becomes: "run script, parse output, handle result."

### 3. Pseudocode Over Prose

```
BEFORE: "When the script encounters conflicts, it will output a JSON object..."
AFTER:  if json.conflicts: resolve_conflicts(json)
```

### 4. Tables Over Paragraphs

Multiple conditions → dispatch block or table.

### 5. Collapse Redundancy

Find the single axiom that derives multiple rules. State axiom, delete rules.
Example: `/mq A B = A → merge-queue → B` replaces 6 procedure descriptions.

### 6. Kill Filler

Delete: "This skill helps you...", examples that restate rules, verification
sections that say "check it worked", notes restating constraints, references
with no URLs, headers for single-line sections.

### 7. Compress Frontmatter

`description:` is for semantic matching. Precise keywords, not full sentences.

### 8. Inline Short Sections

1-2 line sections → merge into nearest section or add as constraint bullet.

## Backup (mandatory before any write)

Before modifying any skill, back up the ENTIRE skill folder:

```
BACKUP_DIR=~/.claude/.backup
TIMESTAMP=$(date +%y%m%d-%H%M)
cp -r {skill_path} $BACKUP_DIR/{skill-name}-backup-$TIMESTAMP
```

Example: `~/.claude/.backup/mq-backup-260207-1430/`

**After optimisation, in the summary:**
1. Mention backup location
2. Ask user: "Delete backup?" — only delete on explicit yes

## Execution: Single Skill

```
1. Backup skill folder → ~/.claude/.backup/{name}-backup-{YYMMDD-HHMM}/
2. Read SKILL.md + all files in skill dir
3. wc -w SKILL.md (baseline)
4. Decide: indexify? (check line count, distinct operations)
5. Apply playbook 1-8
6. Write SKILL.md (+ data/*.md if indexified)
7. Bump version (major if indexified/restructured, minor if compressed)
8. Report: before/after word count, transforms applied, backup path
9. Ask user: "Delete backup at {path}?"
```

## Execution: All Skills

```
1. List skills:
   find ~/.claude/skills -name SKILL.md -not -path '*/examples/*'
   find .claude/skills -name SKILL.md 2>/dev/null

2. Backup ALL targeted skill folders first (before any writes)

3. Per skill → opus sub-agent (parallel, batch 3-4):
   "Read {path}/ entirely.
    Apply skill-optimiser playbook.
    Indexify if >150 lines with >3 operations.
    Write optimised files back.
    Report: name, before/after wc, transforms applied.
    Do NOT change scripts/."

4. Collect reports → summary table:
   | skill | before | after | reduction | transforms |

5. Report: "Backups at ~/.claude/.backup/{name}-backup-{ts}/ — delete all?"
```

## Constraints

- NEVER lose specificity — compress format, not information
- NEVER change scripts — only SKILL.md and data/ content
- Preserve frontmatter (name, description, version, date, tags)
- Preserve trigger conditions in description
- Skip skills <50 lines
- Skip example skills (examples/ dirs)
- data/ files must be self-contained per operation
- SKILL.md must work as standalone if data/ files are missing (graceful fallback)
