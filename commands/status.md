# Series Tracking Status

Display status of all tracked patch series.

**Usage:** `/status [friendly-name]`

**Arguments:**
- `$1`: (Optional) Friendly name to show detailed status for specific series

## Process

### Without Arguments (Overview Mode)

1. **Read index**: Parse `.claude/tracked-series/index.md`
2. **For each tracked series**:
   - Read `metadata.json`
   - Get latest update timestamp
   - Get current status
3. **Display summary table**:
   ```
   | Series               | Status        | Last Updated | Days Since | Message ID |
   |----------------------|---------------|--------------|------------|------------|
   | cache-aware-sched    | needs-revision| 2025-10-16   | 7 days     | cover.17...|
   | yurand-rfc           | under-review  | 2025-10-15   | 8 days     | 20250820...|
   ```
4. **Highlight series needing attention**:
   - Not updated in > 7 days
   - Status = "needs-revision" (author should respond)
   - Status = "awaiting-feedback" (you should review)

### With Argument (Detailed Mode)

1. **Validate series exists**
2. **Read metadata.json**
3. **Display detailed status**:
   ```
   Series: Cache Aware Scheduling
   Message-ID: cover.1760206683.git.tim.c.chen@linux.intel.com
   Status: needs-revision

   Timeline:
   - 2025-10-16: Initial tracking and summary
   - 2025-10-23: Updated - 15 new messages

   Latest Activity:
   - Peter Zijlstra raised concerns about priority (Patch 11)
   - Kernel test robot found 2 UBSAN errors
   - Authors acknowledged bugs, fixes in progress

   Action Items:
   - [High] Fix UBSAN array indexing bugs
   - [High] Adjust LLC balance priority
   - [Medium] Update to C99 loop style

   Files:
   - 2025-10-16-summary.md (initial full summary)
   - 2025-10-23-update.md (delta)
   ```

## Output

- **Overview mode**: Table of all tracked series
- **Detailed mode**: Comprehensive status for one series
- **Suggestions**: Which series need updates or attention
