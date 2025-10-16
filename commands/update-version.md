# Update Series to New Version

Update a tracked series when a new version is posted upstream.

**Usage:** `/update-version <friendly-name> <new-message-id>`

**Arguments:**
- `$1`: Friendly name of the tracked series (e.g., `proxy-exec-donor-migration`)
- `$2`: Message-ID of the new version (e.g., `20251115032931.12345-1-jstultz@google.com`)

## Process

1. **Validate series exists**: Check `.claude/tracked-series/<friendly-name>/` exists
2. **Load current metadata**: Read `metadata.json` to get current version info
3. **Fetch new version**: Use `b4 mbox <new-message-id>` to download new thread
4. **Parse version information**:
   - Extract version from subject line (v23, v24, RFC v5, etc.)
   - Extract title and verify it matches existing series
   - Parse changelog from cover letter if available
5. **Save new snapshot**: Move mbox to tracking directory as `<current-date>.mbox`
6. **Generate version delta summary**: Create `<date>-v<N>-summary.md` with:
   - **Version Changes**: What changed from vN-1 to vN
     - Parse changelog from cover letter
     - Highlight what was fixed/added/removed
   - **New Discussion**: Any initial replies to new version
   - **Comparison to Previous Version**:
     - Resolved action items from previous version
     - New issues introduced
     - Reviewer feedback comparison
   - **Updated Action Items**: What still needs work
   - **Series Status**: Is it closer to acceptance?
7. **Update metadata.json**:
   ```json
   {
     "message_id": "<new-message-id>",
     "message_id_history": ["<old-message-id>", "<new-message-id>"],
     "version": "v23",
     "version_history": ["v22", "v23"],
     "title": "Donor Migration for Proxy Execution",
     "authors": ["John Stultz", "Peter Zijlstra"],
     "first_tracked": "2025-10-16",
     "last_updated": "2025-11-15",
     "status": "under-review",
     "mbox_files": ["2025-10-16.mbox", "2025-11-15.mbox"],
     "summary_files": ["2025-10-16-summary.md", "2025-11-15-v23-summary.md"],
     "version_notes": {
       "v22": "Initial tracking. 6-patch subset for donor migration.",
       "v23": "Addressed Peter's comments on API safety and comments."
     }
   }
   ```
8. **Update index**: Refresh version and last-updated date in `.claude/tracked-series/index.md`

## Output Format

Display summary showing:
- Previous version → New version (v22 → v23)
- Number of patches in new version
- Major changes from changelog
- Current review status
- Link to generated delta summary

## Example

```
Updated proxy-exec-donor-migration: v22 → v23

Changes in v23:
- Addressed Peter Zijlstra's API safety concerns
- Moved get_task_blocked_on() to kernel/locking/mutex.h
- Clarified wake_cpu comment in __set_cpus_allowed_ptr_locked()
- Fixed performance regression in chain migration path

New Discussion: 2 initial replies from Peter

Summary: .claude/tracked-series/proxy-exec-donor-migration/2025-11-15-v23-summary.md
```
