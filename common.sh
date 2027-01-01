#!/usr/bin/env bash
#
# common.sh - Shared utilities, logging, variables, and OS detection

SSE_VERSION="v2.6.1.2"

# Strict variable naming convention (global variables prefixed with SSE_)
SSE_SESSION_IPV4_ONLINE=""
SSE_SESSION_IPV6_ONLINE=""
SSE_SESSION_IPV6_LOCAL=""
SSE_SESSION_BBR_STATUS=""
SSE_SESSION_QDISC_STATUS=""
SSE_SESSION_VNSTAT_VERSION=""
SSE_SESSION_VNSTAT_OUTPUT=""
SSE_SESSION_HOSTNAME=""
SSE_SESSION_OS=""
SSE_SESSION_KERNEL=""
SSE_SESSION_CPU=""
SSE_SESSION_CORES=""
SSE_SESSION_DISK_TYPE=""
SSE_SESSION_CACHE_READY=0

readonly SSE_SWAPFILE="/swapfile"
readonly SSE_MIN_SAFE_RAM_MB=100
readonly SSE_DEFAULT_TIMEZONE="Asia/Shanghai"
SSE_LOG_DIR="/root/server-setup-logs/"
readonly SSE_LOG_FILE="${SSE_LOG_DIR}/server-setup.log"
readonly SSE_SPEEDTEST_LOG_FILE="/root/speedtest.log"

mkdir -p "$SSE_LOG_DIR" 2>/dev/null || true

###### Colors and Styles ######
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly MAGENTA='\033[0;35m'
readonly CYAN='\033[0;36m'
readonly ORANGE='\033[0;33m'
readonly PURPLE='\033[0;35m'
readonly GRAY='\033[0;90m'
readonly LIGHT_GRAY='\033[0;37m'
readonly BOLD='\033[1m'
readonly UNDERLINE='\033[4m'
readonly RESET='\033[0m'

###### Logging Functions ######
# With configurable log levels
log_msg() {
    local level=$1
    local color=$2
    local icon=$3
    shift 3
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "[$timestamp] ${color}${BOLD}[$level]${RESET} ${color}${icon} $*${RESET}" | tee -a "$SSE_LOG_FILE"
}

log_debug()   { log_msg "DEBUG" "$GRAY" "🐛" "$*"; }
log_info()    { log_msg "INFO" "$CYAN" "ℹ️" "$*"; }
log_ok()      { log_msg "SUCCESS" "$GREEN" "✅" "$*"; }
log_warn()    { log_msg "WARN" "$YELLOW" "⚠️" "$*"; }
log_error()   { log_msg "ERROR" "$RED" "❌" "$*"; }

###### System Best Practices ######
backup_file() {
    local target_file="$1"
    if [[ -f "$target_file" ]]; then
        local backup="${target_file}.bak-$(date +%Y%m%d-%H%M%S)"
        log_info "Creating backup of ${target_file} -> ${backup}"
        cp "$target_file" "$backup" && log_ok "Backup created successfully" || log_error "Failed to create backup"
    fi
}

require_root() {
    [[ $EUID -eq 0 ]] || {
        log_error "This script must be run as root"
        exit 1
    }
}

pause() {
    echo
    read -rp "Press Enter to continue..." _
}

print_separator() {
    echo -e "${BLUE}─────────────────────────────────────────────────────${RESET}"
}

banner() {
    clear
    echo -e "${BOLD}${CYAN}╔════════════════════════════════════════════════════════════════╗${RESET}"
    echo -e "${BOLD}${CYAN}║              SERVER SETUP ESSENTIALS ${SSE_VERSION}                    ║${RESET}"
    echo -e "${BOLD}${CYAN}╠════════════════════════════════════════════════════════════════╣${RESET}"
}

section_title() {
    banner
    if type display_system_status >/dev/null 2>&1; then
        display_system_status
    fi
    echo
    echo -e "${BOLD}${MAGENTA}🎯 $*${RESET}"
}

sub_section() {
    echo
    echo -e "${BOLD}${CYAN}🔹 $*${RESET}"
}

ensure_command() {
    local cmd="$1"
    local pkg="${2:-$1}"
    
    if ! command -v "$cmd" &>/dev/null; then
        log_info "Command '$cmd' not found, installing '$pkg'..."
        pkg_install "$pkg"
    fi
}

install_script_dependencies() {
    ensure_command "bc" "bc"
    if [[ "$SSE_OS_TYPE" == "debian" ]]; then
        ensure_command "lsb_release" "lsb-release"
    fi
}

###### OS Detection & Package Manager ######
detect_os() {
    if [[ -f /etc/alpine-release ]]; then
        echo "alpine"
    elif [[ -f /etc/debian_version ]]; then
        echo "debian"
    elif [[ -f /etc/redhat-release ]] || [[ -f /etc/centos-release ]]; then
        echo "centos"
    elif [[ -f /etc/almalinux-release ]] || [[ -f /etc/rocky-release ]]; then
        echo "centos"
    else
        echo "unknown"
    fi
}

detect_package_manager() {
    if command -v apk &>/dev/null; then
        echo "apk"
    elif command -v apt &>/dev/null; then
        echo "apt"
    elif command -v yum &>/dev/null; then
        echo "yum"
    elif command -v dnf &>/dev/null; then
        echo "dnf"
    else
        echo "unknown"
    fi
}

SSE_OS_TYPE=$(detect_os)
SSE_PKG_MANAGER=$(detect_package_manager)

init_package_lists() {
    if [[ "$SSE_OS_TYPE" == "alpine" ]]; then
        SSE_BASE_PACKAGES=("curl" "wget" "nano" "htop" "vnstat" "jq" "bc" "tzdata")
        SSE_NETWORK_PACKAGES=("vnstat" "net-tools" "bind-tools" "iputils" "traceroute")
        SSE_LOG_OPTIMIZATION_PACKAGES=()
        SSE_EXTRA_PACKAGES=("git" "unzip" "screen" "coreutils")
    elif [[ "$SSE_OS_TYPE" == "debian" ]]; then
        SSE_BASE_PACKAGES=("curl" "wget" "nano" "htop" "vnstat" "jq")
        SSE_NETWORK_PACKAGES=("vnstat" "net-tools" "dnsutils" "iputils-ping" "traceroute")
        SSE_LOG_OPTIMIZATION_PACKAGES=("systemd-journal-remote" "logrotate")
        SSE_EXTRA_PACKAGES=("git" "unzip" "screen" "bc")
    else
        SSE_BASE_PACKAGES=("curl" "wget" "nano" "htop" "vnstat" "jq" "bc")
        SSE_NETWORK_PACKAGES=("vnstat" "net-tools" "bind-utils" "iputils" "traceroute")
        SSE_LOG_OPTIMIZATION_PACKAGES=()
        SSE_EXTRA_PACKAGES=("git" "unzip" "screen" "epel-release")
    fi
    readonly SSE_BASE_PACKAGES
    readonly SSE_NETWORK_PACKAGES
    readonly SSE_LOG_OPTIMIZATION_PACKAGES
    readonly SSE_EXTRA_PACKAGES
}
init_package_lists

###### Package Management Wrappers ######
SSE_APT_DIR=""
SSE_APT_WARNINGS=()

finish_apt_session() {
    local warning
    for warning in "${SSE_APT_WARNINGS[@]}"; do
        log_warn "Skipped repository: $warning"
    done
    SSE_APT_WARNINGS=()
    if [[ -n "$SSE_APT_DIR" ]]; then
        rm -rf -- "$SSE_APT_DIR"
        SSE_APT_DIR=""
    fi
}

sse_apt() {
    if [[ -n "$SSE_APT_DIR" ]]; then
        apt-get -o Dir::Etc::sourcelist=/dev/null -o "Dir::Etc::sourceparts=$SSE_APT_DIR" "$@"
    else
        apt-get "$@"
    fi
}

# Filter individual list entries and deb822 stanzas in a private copy.
skip_apt_source() {
    local url="$1" suite="$2" file
    if [[ -z "$SSE_APT_DIR" ]]; then
        SSE_APT_DIR=$(mktemp -d) || return 1
        for file in /etc/apt/sources.list /etc/apt/sources.list.d/*.{list,sources}; do
            [[ -f "$file" ]] || continue
            cp -- "$file" "$SSE_APT_DIR/${file##*/}" || return 1
        done
    fi
    local changed=1
    for file in "$SSE_APT_DIR"/*.{list,sources}; do
        [[ -f "$file" ]] || continue
        awk -v url="$url" -v suite="$suite" -v ext="${file##*.}" '
            BEGIN { if (ext == "sources") RS = "" }
            function matches(uri, dist) {
                sub(/\/+$/, "", uri)
                return uri == url && (suite == "" || suite == dist)
            }
            ext == "list" {
                line = $0
                sub(/^[ \t]*deb(-src)?[ \t]+(\[[^]]*\][ \t]+)?/, "", line)
                split(line, fields, /[ \t]+/)
                if (line == $0 || !matches(fields[1], fields[2])) print
                next
            }
            {
                count = split($0, lines, "\n")
                uris = suites = other = field = ""
                for (i = 1; i <= count; i++) {
                    line = lines[i]
                    if (line ~ /^#/) continue
                    if (line !~ /^[ \t]/) {
                        field = tolower(line)
                        sub(/:.*/, "", field)
                        sub(/^[^:]+:/, "", line)
                    }
                    if (field == "uris") uris = uris " " line
                    else if (field == "suites") suites = suites " " line
                    else other = other lines[i] "\n"
                }
                sub(/^[ \t]+/, "", uris)
                sub(/^[ \t]+/, "", suites)
                nu = split(uris, urls, /[ \t]+/)
                ns = split(suites, dists, /[ \t]+/)
                found = 0
                for (u = 1; u <= nu; u++)
                    for (s = 1; s <= ns; s++)
                        if (matches(urls[u], dists[s])) found = 1
                if (!found) { print $0 "\n"; next }
                for (u = 1; u <= nu; u++)
                    for (s = 1; s <= ns; s++)
                        if (!matches(urls[u], dists[s]))
                            printf "%sURIs: %s\nSuites: %s\n\n", other, urls[u], dists[s]
            }
        ' "$file" > "$file.tmp" || return 1
        if ! cmp -s "$file" "$file.tmp"; then
            mv -- "$file.tmp" "$file" || return 1
            changed=0
        else
            rm -f "$file.tmp"
        fi
    done
    return "$changed"
}

refresh_apt_lists() {
    local output line url suite host retry
    local release="^E: The repository '([^ ]+) ([^ ]+) (InRelease|Release)'"
    local fetch='^E: Failed to fetch ([^ ]+)/dists/([^ /]+)/'
    while ! output=$(LC_ALL=C sse_apt update -o APT::Update::Error-Mode=any -qq 2>&1); do
        retry=0
        while IFS= read -r line; do
            if [[ $line =~ $release || $line =~ $fetch ]]; then
                url=${BASH_REMATCH[1]%/}
                suite=${BASH_REMATCH[2]}
                host=${url#*://}
                host=${host%%/*}
                case "${host%%:*}" in
                    ubuntu.com|*.ubuntu.com|debian.org|*.debian.org|linuxmint.com|*.linuxmint.com) continue ;;
                esac
                [[ "$url" == http://* || "$url" == https://* ]] || continue
                if skip_apt_source "$url" "$suite"; then
                    SSE_APT_WARNINGS+=("$line")
                    retry=1
                fi
            fi
        done <<< "$output"
        if (( ! retry )); then
            echo "$output" >&2
            return 1
        fi
    done
    [[ -z "$output" ]] || echo "$output"
    return 0
}

pkg_update() {
    log_info "Updating package lists..."
    case "$SSE_PKG_MANAGER" in
        apk) apk update ;;
        apt) refresh_apt_lists ;;
        yum|dnf)
            # check-update returns 100 when upgrades are available.
            local status=0
            "$SSE_PKG_MANAGER" check-update -q -y || status=$?
            if (( status != 0 && status != 100 )); then
                return "$status"
            fi
            ;;
        *) log_error "Unsupported package manager: $SSE_PKG_MANAGER"; return 1 ;;
    esac
}

pkg_upgrade() {
    log_info "Upgrading packages..."
    case "$SSE_PKG_MANAGER" in
        apk) apk upgrade ;;
        apt) DEBIAN_FRONTEND=noninteractive sse_apt upgrade --with-new-pkgs -y ;;
        yum|dnf) $SSE_PKG_MANAGER update -y ;;
    esac
}

pkg_install() {
    local packages=("$@")
    log_info "Installing packages: ${packages[*]}"
    case "$SSE_PKG_MANAGER" in
        apk)
            apk update
            apk add "${packages[@]}"
            ;;
        apt)
            refresh_apt_lists || return 1
            DEBIAN_FRONTEND=noninteractive sse_apt install -y "${packages[@]}"
            ;;
        yum|dnf) $SSE_PKG_MANAGER install -y "${packages[@]}" ;;
    esac
}

pkg_remove() {
    local packages=("$@")
    log_info "Removing packages: ${packages[*]}"
    case "$SSE_PKG_MANAGER" in
        apk) apk del "${packages[@]}" ;;
        apt) sse_apt remove -y "${packages[@]}" ;;
        yum|dnf) $SSE_PKG_MANAGER remove -y "${packages[@]}" ;;
    esac
}

pkg_autoremove() {
    log_info "Cleaning up unnecessary packages..."
    case "$SSE_PKG_MANAGER" in
        apk) apk cache clean ;;
        apt) sse_apt autoremove -y ;;
        yum) yum autoremove -y ;;
        dnf) dnf autoremove -y ;;
    esac
}

###### Official Ookla Speedtest CLI Helpers ######
repair_ookla_path() {
    local fallback=/usr/local/bin/speedtest
    local old_version new_version package_version
    [[ "$SSE_OS_TYPE" == "debian" ]] || return 0
    [[ ! -L "$fallback" && -x /usr/bin/speedtest ]] || return 0
    [[ $(dpkg-query -S /usr/bin/speedtest 2>/dev/null) == "speedtest: /usr/bin/speedtest" ]] || return 0
    package_version=$(dpkg-query -W -f='${Status} ${Version}' speedtest 2>/dev/null) || return 0
    new_version=$(/usr/bin/speedtest --version 2>&1) || return 0
    [[ "$new_version" == "Speedtest by Ookla "* ]] || return 0
    new_version=${new_version#Speedtest by Ookla }
    new_version=${new_version%% *}
    [[ "$new_version" =~ ^[0-9]+(\.[0-9]+)+$ ]] || return 0
    [[ "$package_version" == "install ok installed $new_version-"* || "$package_version" == "install ok installed $new_version" ]] || return 0
    local link_options=(-sT)
    if [[ -e "$fallback" ]]; then
        [[ -f "$fallback" && -x "$fallback" && ! "$fallback" -ef /usr/bin/speedtest ]] || return 0
        old_version=$("$fallback" --version 2>&1) || return 0
        [[ "$old_version" == "Speedtest by Ookla "* ]] || return 0
        old_version=${old_version#Speedtest by Ookla }
        old_version=${old_version%% *}
        [[ "$old_version" =~ ^1[.]2[.]0([.][0-9]+)?$ ]] || return 0
        dpkg --compare-versions "$new_version" gt "$old_version" || return 0
        link_options+=(-f)
    else
        dpkg --compare-versions "$new_version" ge 1.2.1 || return 0
    fi

    # Keep cached shell paths working without deleting the fallback first.
    if ! ln "${link_options[@]}" /usr/bin/speedtest "$fallback"; then
        echo "Could not link $fallback to /usr/bin/speedtest." >&2
        return 1
    fi
    hash -r
    echo "Linked $fallback to /usr/bin/speedtest (Ookla $new_version)."
}

is_ookla_speedtest() {
    local version
    version=$(speedtest --version 2>&1) || return 1
    [[ "${version,,}" == *ookla* || "$version" == "Speedtest "[0-9]* ]]
}

install_ookla_speedtest() {
    sub_section "Installing Official Ookla Speedtest CLI"
    
    # Require root privileges
    require_root
    
    # Step 1: Remove conflicting or older versions & prior bintray sources
    log_info "Removing older / conflicting speedtest packages..."
    if [[ "$SSE_OS_TYPE" == "debian" ]]; then
        rm -f /etc/apt/sources.list.d/speedtest.list /etc/apt/sources.list.d/ookla_speedtest-cli.list || return 1
        pkg_update || return 1
        if [[ $(dpkg-query -W -f='${Status}' speedtest-cli 2>/dev/null) == "install ok installed" ]]; then
            sse_apt remove -y speedtest-cli || return 1
        fi
    elif [[ "$SSE_OS_TYPE" == "alpine" ]]; then
        apk del speedtest speedtest-cli 2>/dev/null || true
        rm -f /usr/local/bin/speedtest-cli /usr/bin/speedtest-cli
    elif [[ "$SSE_OS_TYPE" == "centos" ]]; then
        rm -f /etc/yum.repos.d/bintray-ookla-rhel.repo || return 1
        local package
        for package in speedtest speedtest-cli; do
            if rpm -q "$package" >/dev/null 2>&1; then
                "$SSE_PKG_MANAGER" remove -y "$package" || return 1
            fi
        done
    fi

    # Step 2: Ensure curl is present
    ensure_command "curl" "curl"

    # Step 3: Install official Ookla repository & package
    log_info "Setting up official Ookla repository..."
    local install_success=0

    if [[ "$SSE_OS_TYPE" == "debian" ]]; then
        if [[ "${SSE_APT_WARNINGS[*]}" == *packagecloud.io/ookla/speedtest-cli/* || -n "$SSE_APT_DIR" ]]; then
            log_error "APT repository errors prevent setting up the official Ookla repository."
            return 1
        fi
        if ! (set -o pipefail && curl -fsSL "https://packagecloud.io/install/repositories/ookla/speedtest-cli/script.deb.sh?any=true" | bash); then
            log_error "Failed to configure the official Ookla APT repository."
            return 1
        fi
        if ! refresh_apt_lists || [[ -n "$SSE_APT_DIR" || "${SSE_APT_WARNINGS[*]}" == *packagecloud.io/ookla/speedtest-cli/* ]]; then
            log_error "Failed to refresh the Ookla APT repository."
            return 1
        fi
        log_info "Installing official Ookla Speedtest package..."
        if ! DEBIAN_FRONTEND=noninteractive sse_apt install --reinstall -y speedtest; then
            log_error "APT failed to install the Ookla Speedtest package."
            return 1
        fi
        install_success=1
    elif [[ "$SSE_OS_TYPE" == "centos" ]]; then
        if (set -o pipefail && curl -fsSL "https://packagecloud.io/install/repositories/ookla/speedtest-cli/script.rpm.sh?any=true" | bash); then
            log_info "Installing official Ookla Speedtest package..."
            if $SSE_PKG_MANAGER install -y speedtest; then
                install_success=1
            fi
        fi
    elif [[ "$SSE_OS_TYPE" == "alpine" ]]; then
        apk add --no-cache curl tar libc6-compat 2>/dev/null || true
        local arch
        arch=$(uname -m)
        local pkg_arch="linux-x86_64"
        case "$arch" in
            x86_64|amd64)   pkg_arch="linux-x86_64" ;;
            aarch64|arm64)  pkg_arch="linux-aarch64" ;;
            armv7l|armhf)   pkg_arch="linux-armv7l" ;;
            i386|i686)      pkg_arch="linux-i386" ;;
        esac
        
        local temp_dir
        temp_dir=$(mktemp -d)
        if curl -sSL "https://install.speedtest.net/app/cli/ookla-speedtest-1.2.0-${pkg_arch}.tgz" | tar -xzf - -C "$temp_dir" speedtest; then
            mv -f "$temp_dir/speedtest" /usr/local/bin/speedtest
            chmod +x /usr/local/bin/speedtest
            rm -rf "$temp_dir"
            install_success=1
        else
            rm -rf "$temp_dir"
        fi
    fi

    # Step 4: Fallback to direct official binary if package manager repository failed
    hash -r
    if [[ "$SSE_OS_TYPE" != "debian" && $install_success -eq 0 ]]; then
        log_warn "Repository installation did not complete; attempting official binary fallback..."
        local arch
        arch=$(uname -m)
        local pkg_arch="linux-x86_64"
        case "$arch" in
            x86_64|amd64)   pkg_arch="linux-x86_64" ;;
            aarch64|arm64)  pkg_arch="linux-aarch64" ;;
            armv7l|armhf)   pkg_arch="linux-armv7l" ;;
            i386|i686)      pkg_arch="linux-i386" ;;
        esac
        
        local temp_dir
        temp_dir=$(mktemp -d)
        if curl -sSL "https://install.speedtest.net/app/cli/ookla-speedtest-1.2.0-${pkg_arch}.tgz" | tar -xzf - -C "$temp_dir" speedtest; then
            mv -f "$temp_dir/speedtest" /usr/local/bin/speedtest
            chmod +x /usr/local/bin/speedtest
            rm -rf "$temp_dir"
        else
            rm -rf "$temp_dir"
        fi
    fi

    repair_ookla_path || return 1
    # Step 5: Verify installation and pre-accept license / GDPR
    hash -r
    if is_ookla_speedtest; then
        if [[ $install_success -eq 1 && $(command -v speedtest) == /usr/local/bin/speedtest && -x /usr/bin/speedtest ]]; then
            log_warn "/usr/local/bin/speedtest takes precedence over the system package at /usr/bin/speedtest."
        fi
        speedtest --accept-license --accept-gdpr >/dev/null 2>&1 || true
        log_ok "Official Ookla Speedtest CLI installed successfully!"
        return 0
    else
        log_error "Failed to install official Ookla Speedtest CLI"
        return 1
    fi
}

