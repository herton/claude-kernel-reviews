# Kernel Patch Review

Review gitlab merge request from: **$1**

## Process

1. **Get The Merge Request Number**: Extract the merge request number from the URL $1
2. **Get The Repository URL**: Extract the repository URL from $1
3. **Fetch**: Fetch the merge request contents using `git fetch <repository URL> refx/merge-requests/<merge request number>/head`
4. **Checkout**: Checkout FETCH_HEAD into a local branch for review
5. **Index Code**: Run `semcode-index -s .` for semantic code analysis
6. **Review**: Execute comprehensive review using `~/Work/kernel/review-prompts/review-core.md`
   - General series review
   - Patch-by-patch analysis
   - Pattern-based regression checking (29 technical patterns)
7. **Report**: Provide summary and detailed per-patch findings

---

**Note**: Create a sensibly-named review branch based on the merge request number.
