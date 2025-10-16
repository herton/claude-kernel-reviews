#!/bin/bash
# Helper utilities for patch series tracking

# Parse version from cover letter subject line
# Usage: parse_version "path/to/file.mbox"
# Output: Version string (e.g., "v22", "RFC v3", "v5") or empty if not found
parse_version() {
    local mbox_file="$1"

    # Find the cover letter subject (0/N pattern)
    local subject=$(grep -m1 "^Subject:.*\[PATCH.*0/[0-9]" "$mbox_file" | head -1)

    if [ -z "$subject" ]; then
        echo ""
        return 1
    fi

    # Extract version - look for patterns like "v22", "RFC v3", "PATCH v5"
    if echo "$subject" | grep -qE "RFC.*v[0-9]+"; then
        echo "$subject" | grep -oE "RFC v[0-9]+" | head -1
    elif echo "$subject" | grep -qE "\[PATCH v[0-9]+"; then
        echo "$subject" | grep -oE "v[0-9]+" | head -1
    else
        echo "v1"  # Default to v1 if no version specified
    fi
}

# Parse series title from cover letter subject
# Usage: parse_title "path/to/file.mbox"
# Output: Clean series title without version/patch markers
parse_title() {
    local mbox_file="$1"

    # Find the cover letter subject
    local subject=$(grep -m1 "^Subject:.*\[PATCH.*0/[0-9]" "$mbox_file" | head -1)

    if [ -z "$subject" ]; then
        echo ""
        return 1
    fi

    # Remove "Subject: " prefix, [PATCH vXX N/M] markers, and leading/trailing whitespace
    echo "$subject" | \
        sed 's/^Subject: *//' | \
        sed 's/\[PATCH[^]]*\] *//' | \
        sed 's/^[[:space:]]*//' | \
        sed 's/[[:space:]]*$//' | \
        sed 's/ (v[0-9][0-9]*)//'  # Remove trailing (vXX) if present
}

# Normalize title for comparison
# Usage: normalize_title "Cache Aware Scheduling"
# Output: Lowercase, no special chars (e.g., "cache aware scheduling")
normalize_title() {
    local title="$1"
    echo "$title" | \
        tr '[:upper:]' '[:lower:]' | \
        sed 's/[^a-z0-9 ]/ /g' | \
        sed 's/  */ /g' | \
        sed 's/^ *//' | \
        sed 's/ *$//'
}

# Compare version numbers
# Usage: compare_versions "v22" "v23"
# Output: -1 if v1 < v2, 0 if equal, 1 if v1 > v2
compare_versions() {
    local v1="$1"
    local v2="$2"

    # Strip 'v' prefix and 'RFC' if present
    local n1=$(echo "$v1" | sed 's/RFC *//' | sed 's/v//' | grep -oE '[0-9]+')
    local n2=$(echo "$v2" | sed 's/RFC *//' | sed 's/v//' | grep -oE '[0-9]+')

    if [ -z "$n1" ]; then n1=1; fi
    if [ -z "$n2" ]; then n2=1; fi

    if [ "$n1" -lt "$n2" ]; then
        echo "-1"
    elif [ "$n1" -eq "$n2" ]; then
        echo "0"
    else
        echo "1"
    fi
}

# Find matching series by title
# Usage: find_matching_series "mbox_file"
# Output: Friendly name of matching series, or empty if no match
find_matching_series() {
    local mbox_file="$1"
    local tracking_dir=".claude/tracked-series"

    # Parse title from new mbox
    local new_title=$(parse_title "$mbox_file")
    if [ -z "$new_title" ]; then
        return 1
    fi

    local new_title_norm=$(normalize_title "$new_title")

    # Search all tracked series
    for metadata in "$tracking_dir"/*/metadata.json; do
        if [ ! -f "$metadata" ]; then
            continue
        fi

        # Extract title from metadata
        local tracked_title=$(grep -o '"title": *"[^"]*"' "$metadata" | sed 's/"title": *"//' | sed 's/"$//')
        local tracked_title_norm=$(normalize_title "$tracked_title")

        # Simple substring match - could be enhanced with fuzzy matching
        if [ "$new_title_norm" = "$tracked_title_norm" ]; then
            # Extract friendly name from metadata
            grep -o '"friendly_name": *"[^"]*"' "$metadata" | sed 's/"friendly_name": *"//' | sed 's/"$//'
            return 0
        fi
    done

    return 1
}

# Extract authors from cover letter
# Usage: extract_authors "mbox_file"
# Output: JSON array of authors
extract_authors() {
    local mbox_file="$1"

    # Find cover letter section (until first "From mboxrd" after cover)
    local authors=$(grep -m5 "^From: " "$mbox_file" | \
        sed 's/^From: *//' | \
        sed 's/ *<.*>//' | \
        sort -u)

    # Format as JSON array
    echo -n "["
    local first=true
    while IFS= read -r author; do
        if [ -n "$author" ]; then
            if [ "$first" = true ]; then
                first=false
            else
                echo -n ", "
            fi
            echo -n "\"$author\""
        fi
    done <<< "$authors"
    echo "]"
}

# Main dispatcher
case "${1:-help}" in
    parse-version)
        parse_version "$2"
        ;;
    parse-title)
        parse_title "$2"
        ;;
    normalize-title)
        normalize_title "$2"
        ;;
    compare-versions)
        compare_versions "$2" "$3"
        ;;
    find-match)
        find_matching_series "$2"
        ;;
    extract-authors)
        extract_authors "$2"
        ;;
    help|*)
        echo "Usage: $0 <command> [args]"
        echo ""
        echo "Commands:"
        echo "  parse-version <mbox>          Extract version from cover letter"
        echo "  parse-title <mbox>            Extract series title"
        echo "  normalize-title <title>       Normalize title for comparison"
        echo "  compare-versions <v1> <v2>    Compare version numbers (-1/0/1)"
        echo "  find-match <mbox>             Find matching tracked series"
        echo "  extract-authors <mbox>        Extract author list as JSON"
        ;;
esac
