# Patch Series Tracking System

This directory tracks ongoing upstream patch series discussions for systematic review and monitoring.

## Overview

The tracking system allows you to:
- Monitor multiple patch series simultaneously with full version history
- Automatically detect when new versions are posted
- Get comprehensive initial summaries and delta summaries for version updates
- Track review status, action items, and changelog across versions
- Receive updates showing only new activity

## Directory Structure

```
.claude/tracked-series/
├── index.md                    # Index of all tracked series
├── series-utils.sh             # Helper utilities for parsing and matching
├── README.md                   # This file
└── <series-friendly-name>/     # One directory per tracked series
    ├── metadata.json           # Series metadata with version history
    ├── YYYY-MM-DD.mbox        # Snapshot of discussion at each check
    ├── YYYY-MM-DD-summary.md  # Initial comprehensive summary
    └── YYYY-MM-DD-vN-summary.md # Version update summaries
```

## Available Commands

### `/track <message-id> [friendly-name]`

Track a new patch series for ongoing monitoring.

**Features**:
- Automatic version detection from cover letter
- Checks for existing series with matching title
- Prompts if this appears to be a new version of tracked series
- Generates comprehensive initial summary

**Example:**
```bash
/track 20250926032931.27663-1-jstultz@google.com proxy-exec-donor-migration
```

### `/update-version <friendly-name> <new-message-id>`

Update a tracked series when a new version is posted upstream.

**What it does:**
- Fetches new version with b4
- Parses version changes from cover letter
- Generates delta summary comparing versions
- Updates metadata with version history
- Preserves all previous snapshots

**Example:**
```bash
/update-version proxy-exec-donor-migration 20251115032931.54321-1-jstultz@google.com
```

**Output**: Creates `2025-11-15-v23-summary.md` highlighting changes from v22 → v23

### `/update <friendly-name>`

Fetch latest discussion on the current version (same message-id).

**Use case**: Check for new replies, reviewer feedback, or status changes without a new version being posted.

**Example:**
```bash
/update proxy-exec-donor-migration
```

**Output**: Creates `2025-11-15-update.md` with delta showing new activity

### `/status [friendly-name]`

Display status of tracked series.

**Without argument**: Shows table of all tracked series
**With argument**: Shows detailed status for specific series

**Example:**
```bash
/status                           # Overview of all series
/status proxy-exec-donor-migration # Detailed view
```

### `/summarize <mbox-file>`

Generate comprehensive summary of patch series discussion.

**Note**: Usually called automatically by `/track` and `/update-version`, but can be used standalone.

## Enhanced Metadata Schema

Each tracked series has a `metadata.json` with version tracking:

```json
{
  "message_id": "current-message-id",
  "message_id_history": ["old-id", "current-id"],
  "friendly_name": "proxy-exec-donor-migration",
  "title": "Donor Migration for Proxy Execution",
  "version": "v22",
  "version_history": ["v21", "v22"],
  "authors": ["John Stultz", "Peter Zijlstra"],
  "first_tracked": "2025-10-16",
  "last_updated": "2025-10-16",
  "status": "under-review",
  "mbox_files": ["2025-10-16.mbox", "2025-11-15.mbox"],
  "summary_files": ["2025-10-16-summary.md", "2025-11-15-v22-summary.md"],
  "notes": "Brief status notes",
  "version_notes": {
    "v21": "Initial tracking notes",
    "v22": "Update notes"
  }
}
```

## Workflow Examples

### Scenario 1: New Series Posted

```bash
# John Stultz posts new series for first time
/track 20250926032931.27663-1-jstultz@google.com

# Claude detects no existing match, creates new tracking
# Friendly name auto-generated: proxy-exec-donor-migration
# Creates: metadata.json, 2025-10-16.mbox, 2025-10-16-summary.md
```

### Scenario 2: New Version Posted (v22 → v23)

```bash
# v23 is posted upstream
/update-version proxy-exec-donor-migration 20251115032931.54321-1-jstultz@google.com

# Claude:
# - Fetches v23 thread
# - Parses changelog from cover letter
# - Generates delta summary comparing v22 to v23
# - Updates metadata: version="v23", version_history=["v22","v23"]
# - Creates: 2025-11-15.mbox, 2025-11-15-v23-summary.md
```

### Scenario 3: Track New Discussion on Same Version

```bash
# More replies arrive on v22, want to check status
/update proxy-exec-donor-migration

# Claude:
# - Fetches latest thread with same message-id
# - Compares to last snapshot
# - Generates delta: "5 new messages, 2 new Reviewed-by tags"
# - Creates: 2025-11-15-update.md
```

### Scenario 4: Tracking with Version Detection

```bash
# Try to track v23 without realizing v22 is already tracked
/track 20251115032931.54321-1-jstultz@google.com

# Claude detects match and prompts:
# "This appears to be v23 of already-tracked series
#  'proxy-exec-donor-migration' (currently at v22).
#  What would you like to do?
#  [U]pdate existing tracking to v23
#  [N]ew separate tracking
#  [C]ancel"

# User chooses [U], Claude runs /update-version automatically
```

## Helper Utilities

The `series-utils.sh` script provides functions for parsing and matching:

```bash
# Parse version from mbox
.claude/tracked-series/series-utils.sh parse-version <mbox-file>
# Output: "v22"

# Parse title from cover letter
.claude/tracked-series/series-utils.sh parse-title <mbox-file>
# Output: "Donor Migration for Proxy Execution"

# Find matching tracked series
.claude/tracked-series/series-utils.sh find-match <mbox-file>
# Output: "proxy-exec-donor-migration" (or empty if no match)

# Compare versions
.claude/tracked-series/series-utils.sh compare-versions "v22" "v23"
# Output: -1 (v22 < v23)

# Extract authors as JSON
.claude/tracked-series/series-utils.sh extract-authors <mbox-file>
# Output: ["John Stultz", "Peter Zijlstra"]
```

## Series Status Values

- **under-review**: Active review happening, no major blockers
- **needs-revision**: Author needs to post updated version
- **awaiting-feedback**: Waiting for reviewer/maintainer responses
- **accepted**: Series accepted, may be in maintainer tree
- **merged**: Merged to mainline
- **rejected**: Series rejected
- **stalled**: No activity for extended period

## Tips

1. **When new version arrives**: Use `/update-version` not `/track`
   - Preserves history and generates better delta summaries

2. **Check regularly**: Run `/update <friendly-name>` weekly to catch new discussion

3. **Version numbering**: The system auto-detects versions from subject lines
   - `[PATCH v22 0/6]` → version="v22"
   - `[RFC PATCH v3]` → version="RFC v3"
   - No version specified → defaults to "v1"

4. **Title matching**: Fuzzy matching normalizes:
   - Case differences
   - Special characters
   - Extra whitespace
   - So "Cache-Aware Scheduling" matches "cache aware scheduling"

## Integration with Git

All tracked series files are regular files that can be committed to git:

```bash
git add .claude/tracked-series/
git commit -m "Track proxy-exec-donor-migration v22"
```

This gives you version control over your tracking data and full history.

## Maintenance

### Migrate Existing Series to New Schema

For series tracked before the enhanced schema, update `metadata.json` to add:
- `message_id_history`: Array with current message-id
- `version`: Parse from notes or mbox (e.g., "v22")
- `version_history`: Array with current version
- `version_notes`: Object with version-specific notes

### Archive Completed Series

Move from `index.md` Active Series to Completed Series section:
1. Update `status` in metadata.json to final status
2. Move row in index.md from Active to Completed table
