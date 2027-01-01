#!/usr/bin/env bash
#
# Server Setup Essentials - Installer
# Idempotent installer to fetch and setup the modular Server-Setup-Essentials

set -euo pipefail

# Require root
if [[ $EUID -ne 0 ]]; then
    echo -e "\033[0;31m[ERROR] This script must be run as root.\033[0m"
    exit 1
fi

# Centralized repository configuration
GITHUB_USER="ammasood12"
GITHUB_REPO="Server-Setup-Essentials"
BRANCH="main"
RAW_BASE="https://raw.githubusercontent.com/${GITHUB_USER}/${GITHUB_REPO}/${BRANCH}"

# Directory setup
INSTALL_DIR="/opt/sse"
WRAPPER_PATH="/usr/local/bin/sse"

if [[ -d "${INSTALL_DIR}" && -f "${WRAPPER_PATH}" ]]; then
    IS_UPDATE=1
    echo -e "\033[1;36mStarting Server Setup Essentials Update...\033[0m"
else
    IS_UPDATE=0
    echo -e "\033[1;36mStarting Server Setup Essentials Installation...\033[0m"
fi

echo -e "Creating directories..."
mkdir -p "${INSTALL_DIR}"

# Files to download
FILES=(
    "server-setup-essentials.sh"
    "common.sh"
    "display.sh"
    "swap.sh"
    "network.sh"
    "logs.sh"
    "packages.sh"
    "benchmark.sh"
    "hostname.sh"
    "timezone.sh"
    "certs.sh"
)

# Download dependencies (curl)
if ! command -v curl >/dev/null 2>&1; then
    echo -e "Installing curl..."
    if command -v apt-get >/dev/null 2>&1; then
        apt-get update -qq && apt-get install -y curl
    elif command -v yum >/dev/null 2>&1; then
        yum install -y curl
    elif command -v dnf >/dev/null 2>&1; then
        dnf install -y curl
    elif command -v apk >/dev/null 2>&1; then
        apk add --no-cache curl bash
    fi
fi

# Download files
if [[ $IS_UPDATE -eq 1 ]]; then
    echo -e "Updating files from ${RAW_BASE}..."
else
    echo -e "Downloading files from ${RAW_BASE}..."
fi

staging=$(mktemp -d "${INSTALL_DIR}/.download.XXXXXXXX")
trap 'rm -rf -- "$staging"' EXIT

for FILE in "${FILES[@]}"; do
    echo -e "  -> Fetching ${FILE}..."
    curl -fsSL "${RAW_BASE}/${FILE}" -o "$staging/$FILE"
    test -s "$staging/$FILE"
    bash -n "$staging/$FILE"
    chmod 755 "$staging/$FILE"
done

for FILE in "${FILES[@]}"; do
    mv -f "$staging/$FILE" "$INSTALL_DIR/$FILE"
done

# Global command wrapper
if [[ $IS_UPDATE -eq 0 ]]; then
    echo -e "Creating global command at ${WRAPPER_PATH}..."
    cat <<EOF > "${WRAPPER_PATH}"
#!/usr/bin/env bash
exec "${INSTALL_DIR}/server-setup-essentials.sh" "\$@"
EOF
    chmod +x "${WRAPPER_PATH}"
fi

# Migrate existing fallback installations during both install and update.
(
    source "$INSTALL_DIR/common.sh"
    repair_ookla_path
)

NEW_VERSION="unknown"
if [[ -f "${INSTALL_DIR}/common.sh" ]]; then
    NEW_VERSION=$(grep -m1 '^SSE_VERSION=' "${INSTALL_DIR}/common.sh" 2>/dev/null | cut -d'"' -f2 || echo "unknown")
fi

if [[ $IS_UPDATE -eq 1 ]]; then
    echo -e "\033[0;32m[OK] Update complete! Server Setup Essentials is now at version ${NEW_VERSION}.\033[0m"
else
    echo -e "\033[0;32m[OK] Installation complete! (Version: ${NEW_VERSION}) You can now launch the tool by typing: sse\033[0m"
fi
