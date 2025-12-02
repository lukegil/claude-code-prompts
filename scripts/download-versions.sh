#!/bin/bash

#
# Download specific versions of @anthropic-ai/claude-code
#
# Usage:
#   ./scripts/download-versions.sh 1.0.0 1.5.0 2.0.0
#   ./scripts/download-versions.sh --from-file versions.txt
#   ./scripts/download-versions.sh --range 1.0.0 2.0.0  # Download all versions between
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
VERSIONS_DIR="$PROJECT_ROOT/versions"

# Color output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Create versions directory
mkdir -p "$VERSIONS_DIR"

# Function to download a single version
download_version() {
    local version="$1"
    local version_dir="$VERSIONS_DIR/$version"

    if [ -d "$version_dir" ]; then
        log_warn "Version $version already exists at $version_dir, skipping..."
        return 0
    fi

    log_info "Downloading @anthropic-ai/claude-code@$version..."

    # Create version directory
    mkdir -p "$version_dir"

    # Download using npm pack
    cd "$version_dir"
    if npm pack "@anthropic-ai/claude-code@$version" 2>/dev/null; then
        # Extract the tarball
        tar -xzf anthropic-ai-claude-code-*.tgz

        # Move contents from package/ to version root
        mv package/* .
        rm -rf package
        rm anthropic-ai-claude-code-*.tgz

        log_success "Downloaded version $version to $version_dir"

        # Show some info
        if [ -f "package.json" ]; then
            local actual_version=$(node -p "require('./package.json').version")
            log_info "  Actual version: $actual_version"
        fi

        # Check for both cli.js and cli.mjs (older versions used .mjs)
        if [ -f "cli.js" ]; then
            local size=$(du -h cli.js | cut -f1)
            log_info "  cli.js size: $size"
        elif [ -f "cli.mjs" ]; then
            local size=$(du -h cli.mjs | cut -f1)
            log_info "  cli.mjs size: $size"
        else
            log_warn "  No cli.js or cli.mjs found!"
        fi

        return 0
    else
        log_error "Failed to download version $version"
        rm -rf "$version_dir"
        return 1
    fi
}

# Function to list available versions from npm
list_available_versions() {
    log_info "Fetching available versions from npm..."
    npm view @anthropic-ai/claude-code versions --json | jq -r '.[]' | sort -V
}

# Function to get versions in range
get_versions_in_range() {
    local start_version="$1"
    local end_version="$2"

    log_info "Getting versions between $start_version and $end_version..."
    npm view @anthropic-ai/claude-code versions --json | jq -r '.[]' | sort -V | awk -v start="$start_version" -v end="$end_version" '
        $0 == start {flag=1}
        flag {print}
        $0 == end {flag=0}
    '
}

# Parse arguments
if [ $# -eq 0 ]; then
    echo "Usage:"
    echo "  $0 1.0.0 1.5.0 2.0.0              # Download specific versions"
    echo "  $0 --from-file versions.txt       # Download versions from file"
    echo "  $0 --range 1.0.0 2.0.0            # Download all versions in range"
    echo "  $0 --list                         # List all available versions"
    echo "  $0 --latest N                     # Download N latest versions"
    exit 1
fi

# Handle special flags
case "$1" in
    --list)
        list_available_versions
        exit 0
        ;;
    --latest)
        if [ -z "$2" ]; then
            log_error "Please specify number of versions: --latest N"
            exit 1
        fi
        log_info "Downloading $2 latest versions..."
        versions=$(npm view @anthropic-ai/claude-code versions --json | jq -r '.[]' | sort -V | tail -n "$2")
        for version in $versions; do
            download_version "$version"
        done
        log_success "Downloaded $2 latest versions"
        exit 0
        ;;
    --range)
        if [ -z "$2" ] || [ -z "$3" ]; then
            log_error "Please specify start and end versions: --range START END"
            exit 1
        fi
        versions=$(get_versions_in_range "$2" "$3")
        total=$(echo "$versions" | wc -l | tr -d ' ')
        log_info "Found $total versions in range"
        for version in $versions; do
            download_version "$version"
        done
        log_success "Downloaded all versions in range"
        exit 0
        ;;
    --from-file)
        if [ -z "$2" ] || [ ! -f "$2" ]; then
            log_error "Please specify a valid file: --from-file FILE"
            exit 1
        fi
        log_info "Reading versions from $2..."
        while IFS= read -r version; do
            # Skip empty lines and comments
            [[ -z "$version" || "$version" =~ ^# ]] && continue
            download_version "$version"
        done < "$2"
        log_success "Downloaded all versions from file"
        exit 0
        ;;
esac

# Download specific versions passed as arguments
success_count=0
fail_count=0

for version in "$@"; do
    if download_version "$version"; then
        ((success_count++))
    else
        ((fail_count++))
    fi
done

echo ""
log_success "Successfully downloaded: $success_count"
if [ $fail_count -gt 0 ]; then
    log_error "Failed to download: $fail_count"
fi

echo ""
log_info "All versions stored in: $VERSIONS_DIR"
log_info "Directory structure:"
ls -lh "$VERSIONS_DIR" | tail -n +2 | awk '{print "  " $9 " (" $5 ")"}'
