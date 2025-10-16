# Kernel Patch Review

Review patch series with message-id: **$1**

## Process

1. **Fetch & Apply**: Use `b4 shazam -l $1` to fetch and apply the series
2. **Index Code**: Run `semcode-index -s .` for semantic code analysis
3. **Review**: Execute comprehensive review using `/home/jlelli/Work/kernel/review-prompts/review-core.md`
   - General series review
   - Patch-by-patch analysis
   - Pattern-based regression checking (29 technical patterns)
4. **Report**: Provide summary and detailed per-patch findings

---

**Note**: Create a sensibly-named review branch based on `origin/master` or `tip/master` (check cover letter for base commit guidance).
