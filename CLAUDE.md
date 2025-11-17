# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is guidance for working with Linux kernel source trees. The kernel uses the Kbuild system for building and follows strict coding and submission standards documented in `Documentation/process/`.

To determine the kernel version, check the top-level Makefile for VERSION, PATCHLEVEL, SUBLEVEL, and EXTRAVERSION variables, or run `make kernelversion`.

## Essential Build Commands

### Configuration
- `make help` - Show all available targets and configuration options
- `make defconfig` - Create default configuration
- `make menuconfig` - Interactive configuration menu (ncurses-based)
- `make oldconfig` - Update config from existing .config file

### Building
- `make` or `make all` - Build vmlinux kernel and all modules
- `make vmlinux` - Build bare kernel only
- `make modules` - Build all modules
- `make -j$(nproc)` - Parallel build using all CPU cores
- `make V=1` - Verbose build (show full commands)
- `make C=1` - Enable sparse checking on re-compiled files
- `make C=2` - Enable sparse checking on all source files
- `make W=1` - Enable extra compiler warnings

### External Modules
- `make M=path/to/module` - Build specific external module
- `make modules_prepare` - Prepare for building external modules

### Cleaning
- `make clean` - Remove most generated files, keep config
- `make mrproper` - Remove all generated files including config
- `make distclean` - mrproper + remove editor backups and patches

### Documentation
- `make htmldocs` - Generate HTML documentation
- `make pdfdocs` - Generate PDF documentation

### Static Analysis
- `scripts/checkpatch.pl --git HEAD` - Check last commit for style violations
- `scripts/checkpatch.pl --file path/to/file.c` - Check specific file
- `make coccicheck` - Run Coccinelle semantic patches
- `make clang-analyzer` - Run clang static analyzer

### Testing
- `make kselftest` - Build and run kernel selftests
- `make kselftest-all` - Build all selftests
- `make kselftest-install` - Install selftests

### Code Navigation
- `make cscope` - Generate cscope index
- `make tags` or `make TAGS` - Generate tags for editors
- `make gtags` - Generate GNU GLOBAL index

### Rust Support
- `make rustavailable` - Check if Rust toolchain is available
- `make CLIPPY=1` - Enable clippy linter for Rust code
- `make rustfmt` - Reformat Rust code
- `make rustfmtcheck` - Check Rust code formatting
- `make rustdoc` - Generate Rust documentation

## Code Architecture

### Top-Level Directory Structure
- `arch/` - Architecture-specific code (x86, arm64, etc.)
- `block/` - Block layer (I/O scheduling, etc.)
- `crypto/` - Cryptographic API and algorithms
- `drivers/` - Device drivers organized by subsystem
- `fs/` - Filesystem implementations
- `include/` - Header files (kernel and UAPI)
- `init/` - Kernel initialization code
- `io_uring/` - io_uring subsystem
- `ipc/` - Inter-process communication
- `kernel/` - Core kernel code (scheduler, locking, etc.)
- `lib/` - Library routines (string functions, etc.)
- `mm/` - Memory management
- `net/` - Networking stack
- `rust/` - Rust infrastructure and abstractions
- `samples/` - Sample code for various subsystems
- `scripts/` - Build scripts and development tools
- `security/` - Security frameworks (SELinux, AppArmor, etc.)
- `sound/` - Sound subsystem (ALSA)
- `tools/` - User-space tools for testing and development
- `usr/` - Built-in initramfs images
- `virt/` - Virtualization support (KVM)

### Key Subsystems
- **Scheduler**: `kernel/sched/` - CPU scheduling policies and load balancing
- **Memory Management**: `mm/` - Page allocation, virtual memory, slabs
- **VFS**: `fs/` - Virtual File System layer
- **Networking**: `net/` - Protocol stacks (TCP/IP, etc.)
- **Device Model**: `drivers/base/` - Driver core and device management

### Build System
- Uses Kbuild (recursive make-based build system)
- Configuration via Kconfig files (`.config` generated)
- Each directory has its own Makefile and Kconfig
- `scripts/` contains build infrastructure

## Coding Standards

### Style Guidelines
- Follow `Documentation/process/coding-style.rst`
- 8-character tabs for indentation (strictly enforced)
- Max 80 columns preferred, 100 columns hard limit for some contexts
- Use `scripts/checkpatch.pl` to verify style compliance
- Run checkpatch with: `scripts/checkpatch.pl --git HEAD`
- Ignore errors/warnings about Cursor/Claude email addresses

### Patch/Commit Format
- Follow `Documentation/process/submitting-patches.rst`
- Commit messages should describe **why**, not just what
- Use imperative mood: "Fix bug" not "Fixed bug" or "This patch fixes"
- Reference format: `commit <12+ char SHA> ("oneline summary")`
- Changelog = Linux kernel patch style commit message
- See `Documentation/process/submitting-patches.rst::"Describe your changes"`

### Attribution and Sign-off
When creating commits for this repository:
- Add `Co-developed-by: CLAUDE <model-name>`
- Add `Signed-off-by: Juri Lelli <juri.lelli@redhat.com>`
- Sign-off certifies Developer Certificate of Origin (DCO)

### Code Quality
- One logical change per patch
- Test your changes before submission
- Run relevant selftests where applicable
- Check for build warnings with `make W=1`
- Use sparse for static analysis: `make C=2`

## Patch Review Workflow

### Reviewing Patches on Branch
When asked to review patches, check if current branch has changes on top of a baseline (typically `origin/master`, `tip/master`, or `tip/sched/core`).

### Using b4 for Review
When given a unique message-id (e.g., `review 20250820010415.699353-1-user@domain.com`):
1. Consider information from cover letter from the series to decide where to base the patches (it might contain a base commit id or a linux version number)
2. Create a branch with sensible name usually based on `origin/master` or `tip/master`
3. Use `b4 shazam -l <message-id>` to fetch and apply the series
4. Review the applied changes

### Review with prompts and semcode
Use prompt /home/jlelli/Work/kernel/review-prompts/review-core.md for
implementing the review process. Do a general and a patch by patch thorough
review and provide both a general summary and patch by patch
comments/suggestions in a single document at the end.
Index code with 'semcode-index -s .' before starting the review.

## Development Tools

### Key Scripts
- `scripts/checkpatch.pl` - Code style checker (mandatory before submission)
- `scripts/get_maintainer.pl` - Find maintainers for a file/patch
- `scripts/checkstack.pl` - Stack usage analysis
- `scripts/bloat-o-meter` - Compare object sizes between builds
- `scripts/coccicheck` - Semantic patch application

### Configuration Files
- `.clang-format` - Clang format configuration for kernel style
- `.editorconfig` - Editor configuration for consistent formatting
- `.gitignore` - Git ignore patterns
- `MAINTAINERS` - Subsystem maintainer contacts and patterns

## Important References

- Main documentation: `Documentation/` (use `make htmldocs` to render)
- Process documentation: `Documentation/process/`
- Coding style: `Documentation/process/coding-style.rst`
- Submitting patches: `Documentation/process/submitting-patches.rst`
- Submit checklist: `Documentation/process/submit-checklist.rst`
- Kernel development process: `Documentation/process/development-process.rst`

## Notes

- This is a git repository; main branch is `master`
- GNU Make >= 4.0 required for building
- See `Documentation/process/changes.rst` for full build requirements
- External module builds use `M=` parameter to specify module directory
- Out-of-tree builds supported with `O=` parameter
