#!/usr/bin/env bash
#
# packages.sh - Package management and installation

install_packages() {
    section_title "Package Installation"
    echo
    echo "   1) Essential tools (curl, wget, nano, htop, vnstat)"
    echo "   2) Development tools (git, unzip, screen)"
    echo "   3) Network tools (Ookla speedtest, traceroute, ethtool, net-tools)"
    echo "   4) System Update & Upgrade"
    echo "   5) All recommended packages"
    echo "   6) Custom selection"
    echo "   0) Cancel"
    echo
    
    read -rp "   Choose option [0-6]: " pkg_choice 
    
    local packages=()
    local install_ookla=0
    
    case $pkg_choice in
        1) packages=("curl" "wget" "nano" "htop" "vnstat") ;;
        2) packages=("git" "unzip" "screen") ;;
        3) 
            if [[ "$SSE_OS_TYPE" == "debian" ]]; then
                packages=("traceroute" "ethtool" "net-tools" "dnsutils")
            elif [[ "$SSE_OS_TYPE" == "alpine" ]]; then
                packages=("traceroute" "ethtool" "net-tools" "bind-tools")
            else
                packages=("traceroute" "ethtool" "net-tools" "bind-utils")
            fi
            install_ookla=1
            ;;
        4) 
            run_system_update_enhanced || pause
            return
            ;;
        5) 
            packages=("${SSE_BASE_PACKAGES[@]}")
            if [[ "$SSE_OS_TYPE" == "centos" ]] && [[ ! " ${packages[*]} " =~ " epel-release " ]]; then
                packages+=("epel-release")
            fi
            ;;
        6) 
            echo "Enter package names separated by spaces:"
            read -r -a packages
            ;;
        0) 
            log_warn "Package installation cancelled"
            return
            ;;
        *) 
            log_warn "Invalid choice"
            return
            ;;
    esac
    
    if [[ ${#packages[@]} -eq 0 && $install_ookla -eq 0 ]]; then 
        log_warn "No packages selected"
        return
    fi
    
    if [[ ${#packages[@]} -gt 0 ]]; then
        echo -e "Packages to install: ${CYAN}${packages[*]}${RESET}"
    fi
    if [[ $install_ookla -eq 1 ]]; then
        echo -e "Additional tools:   ${CYAN}Official Ookla Speedtest CLI${RESET}"
    fi
    read -rp "Proceed with installation? (y/N): " confirm
    [[ $confirm =~ ^[Yy]$ ]] || { log_warn "Installation cancelled"; return; }
    
    if [[ ${#packages[@]} -gt 0 ]]; then
        pkg_update
        pkg_install "${packages[@]}" && log_ok "Packages installed successfully" || log_error "Some packages failed to install"
    fi
    if [[ $install_ookla -eq 1 ]]; then
        install_ookla_speedtest || { pause; return 0; }
    fi
    pause
}

run_system_update_enhanced() {
    local confirm
    section_title "System Update & Upgrade"
    
    echo -e "${YELLOW}This will perform the following actions:${RESET}"
    echo "  🔄 Update package lists"
    echo "  ⬆️  Upgrade installed packages"
    if [[ "$SSE_PKG_MANAGER" == apk ]]; then
        echo "  🧹 Clear the package cache"
    else
        echo "  🧹 Remove unused dependencies"
    fi
    echo
    
    read -rp "   Proceed with system update? (y/N): " confirm || return 1
    [[ $confirm =~ ^[Yy]$ ]] || { log_warn "Update cancelled"; return 1; }
    
    sub_section "Step 1: Updating Package Lists"
    pkg_update || { log_error "Package list update failed. Upgrade skipped."; return 1; }
    
    sub_section "Step 2: Upgrading Packages"
    echo -e "${YELLOW}Note: This may take several minutes...${RESET}"
    pkg_upgrade || { log_error "Package upgrade failed. Cleanup skipped."; return 1; }
    repair_ookla_path || { pause; return 1; }
    
    sub_section "Step 3: Cleaning Up"
    pkg_autoremove || { log_error "Packages upgraded, but cleanup failed."; return 1; }
    
    if [[ "$SSE_OS_TYPE" == "centos" ]]; then
        if [[ -f /var/run/reboot-required ]] || needs-restarting -r 2>/dev/null | grep -q "Reboot is required"; then
            log_warn "⚠️  System reboot is recommended!"
        fi
    else
        if [[ -f /var/run/reboot-required ]]; then
            log_warn "⚠️  System reboot is required!"
        fi
    fi
    
    log_ok "System update completed"
    if [[ ${1:-} != setup ]]; then
        finish_apt_session
        pause
    fi
}
