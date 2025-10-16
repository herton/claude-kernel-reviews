# Update Tracked Series

Fetch latest discussion and generate delta summary for a tracked series.

**Usage:** `/update <friendly-name>`

**Arguments:**
- `$1`: Friendly name of the tracked series (e.g., `cache-aware-scheduling`)

## Process

1. **Validate series exists**: Check `.claude/tracked-series/<friendly-name>/` exists
2. **Load metadata**: Read `metadata.json` to get message-id and last update date
3. **Fetch latest thread**: Use `b4 mbox <message-id>` to download updated thread
4. **Save new snapshot**: Move mbox to tracking directory as `<current-date>.mbox`
5. **Compare snapshots**: Analyze differences between latest and previous mbox:
   - Count new messages
   - Identify new reviewers
   - Extract new discussion topics
   - Find new tags (Acked-by, Reviewed-by, etc.)
6. **Generate delta summary**: Create `<current-date>-update.md` with:
   - **What's New**: Summary of activity since last check
   - **New Reviewer Feedback**: Comments added since last update
     - Group by patch and topic
     - Highlight critical issues or blockers
   - **New Action Items**: Additional work requested
   - **Status Changes**: New tags received, disposition changes
   - **Updated Conclusions**: Has the series moved closer to acceptance?
7. **Update metadata**: Modify `metadata.json`:
   - Update `last_updated` timestamp
   - Append new mbox filename to `mbox_files` array
   - Update `status` if changed
8. **Update index**: Refresh last-updated date in `.claude/tracked-series/index.md`

## Output Format

Display delta summary highlighting:
- Number of new messages
- Key new developments
- Whether action is needed from maintainers
- Current series disposition

If no changes detected, report "No new activity since <last-update-date>".
