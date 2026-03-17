#!/usr/bin/env bash
set -euo pipefail

# claude-destrava-questoes installer
# Usage: curl -fsSL https://claude.ai/install.sh | bash

REPO="NUTRAMIM/claude-destrava-questoes"
INSTALL_DIR="${INSTALL_DIR:-/usr/local/bin}"
BIN_NAME="destrava-questoes"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

info()    { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }
die()     { error "$*"; exit 1; }

# Detect OS and architecture
detect_platform() {
    local os arch

    case "$(uname -s)" in
        Linux*)  os="linux" ;;
        Darwin*) os="darwin" ;;
        CYGWIN*|MINGW*|MSYS*) os="windows" ;;
        *) die "Unsupported operating system: $(uname -s)" ;;
    esac

    case "$(uname -m)" in
        x86_64|amd64) arch="amd64" ;;
        arm64|aarch64) arch="arm64" ;;
        armv7l) arch="armv7" ;;
        *) die "Unsupported architecture: $(uname -m)" ;;
    esac

    echo "${os}-${arch}"
}

# Check required dependencies
check_deps() {
    local missing=()
    for dep in curl tar; do
        command -v "$dep" &>/dev/null || missing+=("$dep")
    done
    if [[ ${#missing[@]} -gt 0 ]]; then
        die "Missing required dependencies: ${missing[*]}"
    fi
}

# Get latest release version from GitHub
get_latest_version() {
    curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" \
        | grep '"tag_name"' \
        | sed -E 's/.*"tag_name": *"([^"]+)".*/\1/'
}

# Download and install
install() {
    local platform version download_url tmpdir

    check_deps

    platform=$(detect_platform)
    info "Detected platform: ${platform}"

    version=$(get_latest_version 2>/dev/null || echo "")
    if [[ -z "$version" ]]; then
        die "Could not determine latest version. Check your internet connection."
    fi
    info "Latest version: ${version}"

    download_url="https://github.com/${REPO}/releases/download/${version}/${BIN_NAME}-${platform}.tar.gz"

    tmpdir=$(mktemp -d)
    trap 'rm -rf "$tmpdir"' EXIT

    info "Downloading ${BIN_NAME} ${version}..."
    curl -fsSL "$download_url" -o "${tmpdir}/${BIN_NAME}.tar.gz" \
        || die "Download failed. URL: ${download_url}"

    info "Extracting..."
    tar -xzf "${tmpdir}/${BIN_NAME}.tar.gz" -C "$tmpdir"

    # Determine install location (prefer user-local if no sudo)
    if [[ ! -w "$INSTALL_DIR" ]]; then
        if command -v sudo &>/dev/null; then
            info "Installing to ${INSTALL_DIR} (requires sudo)..."
            sudo install -m 755 "${tmpdir}/${BIN_NAME}" "${INSTALL_DIR}/${BIN_NAME}"
        else
            INSTALL_DIR="$HOME/.local/bin"
            mkdir -p "$INSTALL_DIR"
            warn "No write access to /usr/local/bin and sudo not found."
            info "Installing to ${INSTALL_DIR} instead..."
            install -m 755 "${tmpdir}/${BIN_NAME}" "${INSTALL_DIR}/${BIN_NAME}"
        fi
    else
        install -m 755 "${tmpdir}/${BIN_NAME}" "${INSTALL_DIR}/${BIN_NAME}"
    fi

    info "Installed ${BIN_NAME} to ${INSTALL_DIR}/${BIN_NAME}"

    # Warn if install dir is not in PATH
    if [[ ":$PATH:" != *":${INSTALL_DIR}:"* ]]; then
        warn "${INSTALL_DIR} is not in your PATH."
        warn "Add the following to your shell profile:"
        warn "  export PATH=\"${INSTALL_DIR}:\$PATH\""
    fi

    info "Installation complete! Run '${BIN_NAME} --help' to get started."
}

install
