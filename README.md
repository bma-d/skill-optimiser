# skill-optimiser

A Claude Code skill that compresses `SKILL.md` files for minimum tokens without losing specificity.

Every `SKILL.md` token is injected into context on every invocation — wasted tokens = wasted money + displaced useful context. This skill applies a structured 8-transform playbook to squeeze out format bloat while preserving all information.

## What it does

- **Single mode**: `/skill-optimiser <name>` optimises one skill inline
- **All mode**: `/skill-optimiser all` sweeps every installed skill via parallel sub-agents
- **Indexify**: Splits large multi-operation skills into a thin router + `data/` files for JIT context loading
- **Safety**: Mandatory backups before writes, hash-based change detection, validation with automatic rollback

## The Playbook

8 transforms applied in order (structure → prose → semantic → cosmetic):

| # | Transform | What it does |
|---|-----------|--------------|
| 1 | Indexify | Split multi-op skills into router + `data/{op}.md` files |
| 2 | Scripts | Extract long procedures to `scripts/` |
| 3 | Pseudocode | Convert prose to `if X: Y` |
| 4 | Tables | Convert condition lists to dispatch tables |
| 5 | Collapse | Find single axiom that derives N rules, delete rules |
| 6 | Kill filler | Remove intro fluff, restated examples, verification noise |
| 7 | Frontmatter | Keywords over sentences in `description:` |
| 8 | Inline | Merge 1-2 line sections into nearest neighbour |

## Installation

```bash
git clone https://github.com/bma-d/skill-optimiser.git /tmp/skill-optimiser \
  && mkdir -p ~/.claude/skills \
  && cp -r /tmp/skill-optimiser/skill-optimiser ~/.claude/skills/skill-optimiser \
  && rm -rf /tmp/skill-optimiser \
  && echo "Installed to ~/.claude/skills/skill-optimiser"
```

## Usage

```bash
# Optimise a single skill
/skill-optimiser my-skill

# Optimise all installed skills (parallel)
/skill-optimiser all --parallel 3

# Dry run (preview changes without writing)
/skill-optimiser all --dry-run

# Force re-optimisation (skip hash cache)
/skill-optimiser my-skill --force
```

## How this skill was built

This skill was bootstrapped and then **optimised by running itself against itself** — repeatedly. The `backup-logs/` directory contains the full archaeological record of this self-referential evolution.

### Evolution timeline (12 iterations, ~57 minutes)

The skill went from a verbose 500-word v2.1.0 to a dense 490-word v3.16.0 that does significantly more:

| Version | Key change |
|---------|-----------|
| v2.1.0 | Initial verbose prose — full paragraphs, inline code examples, expanded explanations |
| v3.0.0 | Major restructure: collapsed to concise playbook format |
| v3.2.0 | Playbook converted to table (transform #4: Tables Over Paragraphs — eating its own dogfood) |
| v3.3.0 | Aggressive compression — removed redundant headers, inlined constraints |
| v3.4.0 | Intro collapsed to single axiom: "compress format, never information" |
| v3.6.0 | Added <3% reduction threshold, logging, validation |
| v3.7.0 | Added hash-based change detection, token estimation |
| v3.8.0 | Structured into pre-flight / post-write phases with early exit |
| v3.10.0 | Persistent `.last-optimiser-hash` per skill folder |
| v3.12.0 | Hash covers all skill files (*.md, *.sh), configurable parallelism |
| v3.14.0 | `--dry-run` flag, refined hash command |
| v3.16.0 | `--force` flag, `--model` selection, post-playbook diffing, smarter validation |

Each backup in `backup-logs/` is a timestamped snapshot of the `SKILL.md` at that point. The `optimiser-log.md` records the word/char counts across all iterations.

### What's interesting

The optimiser consistently applied its own transforms to itself:
- **Transform #4 (Tables)** turned the playbook from prose sections into a dispatch table at v3.2.0
- **Transform #5 (Collapse)** reduced the constraints section to the single axiom at v3.4.0
- **Transform #6 (Kill filler)** removed its own "This skill helps you..." intro text at v3.0.0
- **Transform #8 (Inline)** merged standalone constraint bullets into the playbook preamble at v3.8.0

The word count bounced up and down because compression competed with feature additions (hash caching, validation, dry-run, --force). The skill got *denser* — more capability per token — rather than just shorter.

## Project structure

```
skill-optimiser/
  SKILL.md                  # The skill definition (current v3.16.0)
  scripts/
    backup.sh               # Backup utility
  .last-optimiser-hash      # Hash cache for change detection

backup-logs/
  optimiser-log.md          # Word/char count log across all iterations
  skill-optimiser-backup-260207-1752/   # v2.1.0 — initial
  skill-optimiser-backup-260207-1754/   # v3.0.0
  skill-optimiser-backup-260207-1757/   # v3.2.0
  skill-optimiser-backup-260207-175945/ # v3.3.0
  skill-optimiser-backup-260207-180113/ # v3.4.0
  skill-optimiser-backup-260207-180345/ # v3.6.0
  skill-optimiser-backup-260207-180658/ # v3.7.0
  skill-optimiser-backup-260207-180937/ # v3.8.0
  skill-optimiser-backup-260207-181315/ # v3.10.0
  skill-optimiser-backup-260207-181633/ # v3.12.0
  skill-optimiser-backup-260207-182037/ # v3.14.0
  skill-optimiser-backup-260207-184506/ # v3.16.0
```

## License

MIT
