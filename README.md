# Claude Code Linux Kernel Review Workflow

This repository contains a workflow configuration for [Claude Code](https://claude.com/code) to assist with Linux kernel patch reviews. It provides commands, prompts, and settings to streamline the kernel development and review process.

## Overview

The workflow includes:

- **Custom slash commands** for common kernel review tasks (review, track, status, summarize, update)
- **Project instructions** (CLAUDE.md) with kernel-specific guidance for Claude
- **MCP server configuration** for semcode integration
- **Patch series tracking** to manage ongoing reviews

## Prerequisites

Before using this workflow, you need to install the following tools:

### 1. review-prompts

Provides structured prompts for conducting thorough kernel patch reviews.

```bash
git clone https://github.com/masoncl/review-prompts.git
```

By default, the workflow expects review prompts at:
```
~/Work/kernel/review-prompts/review-core.md
```

If you install it elsewhere, update the path in `CLAUDE.md`.

### 2. semcode

A semantic code indexing tool from Meta that enables better code navigation and understanding.

```bash
git clone https://github.com/facebookexperimental/semcode.git
cd semcode
# Follow installation instructions in the semcode repository
```

Make sure `semcode-index` is available in your PATH.

## Installation

To use this workflow with your Linux kernel repository:

### 1. Clone this repository

```bash
git clone https://github.com/jlelli/claude-kernel-reviews.git
```

### 2. Navigate to your kernel repository

```bash
cd /path/to/your/linux/kernel
```

### 3. Create the .claude directory

```bash
mkdir -p .claude
```

### 4. Create symlinks

Symlink the workflow files into your kernel repository:

```bash
# Symlink CLAUDE.md to the root of your kernel tree
ln -s /path/to/claude-kernel-reviews/CLAUDE.md .

# Symlink commands directory
ln -s /path/to/claude-kernel-reviews/commands .claude/commands

# Symlink configuration files
ln -s /path/to/claude-kernel-reviews/mcp-config.json .claude/mcp-config.json
ln -s /path/to/claude-kernel-reviews/settings.local.json .claude/settings.local.json

# Symlink tracked-series directory
ln -s /path/to/claude-kernel-reviews/tracked-series .claude/tracked-series
```

### 5. Verify installation

Check that symlinks are created correctly:

```bash
ls -la .claude/
ls -la CLAUDE.md
```

### 6. Add to .gitignore

Add the following to your kernel repository's `.git/info/exclude` (or `.gitignore`):

```
# Claude Code workflow
/.claude/
/CLAUDE.md
```

This prevents the workflow files from being committed to your kernel repository.

## Usage

Once installed, you can use Claude Code in your kernel repository with the custom slash commands:

### Available Commands

- `/review <message-id>` - Fetch and review a patch series from lore.kernel.org
- `/track <message-id>` - Track a patch series for ongoing review
- `/status` - Show status of tracked patch series
- `/summarize <message-id>` - Generate a summary of a patch series
- `/update <series-name>` - Update a tracked series with new version
- `/update-version` - Update kernel version baseline for tracking

### Example Workflow

1. **Start Claude Code** in your kernel repository:
   ```bash
   cd /path/to/your/linux/kernel
   claude
   ```

2. **Review a patch series**:
   ```
   /review 20250820010415.699353-1-user@domain.com
   ```

3. **Track it for ongoing work**:
   ```
   /track 20250820010415.699353-1-user@domain.com
   ```

4. **Check status of tracked series**:
   ```
   /status
   ```

## Configuration

### Review Prompts Location

The default location for review prompts is specified in `CLAUDE.md`:
```
/home/jlelli/Work/kernel/review-prompts/review-core.md
```

Update this path if you've installed review-prompts elsewhere.

### MCP Configuration

The `mcp-config.json` file configures the semcode MCP server.

## Notes

- This workflow is designed for kernel maintainers and contributors who review patches regularly
- The commands use `b4` tool for fetching patch series from mailing lists
- Code indexing with `semcode` is performed automatically during reviews for better context
- All workflow state is maintained in the `tracked-series/` directory

## Contributing

To contribute improvements to this workflow:

1. Fork this repository
2. Make your changes
3. Test with a kernel repository
4. Submit a pull request

## License

This workflow configuration follows the same license as your kernel development process.
