#!/usr/bin/env bash
#
# benchmark.sh - Benchmarks and media checking tools

benchmark_menu() {
    while true; do
        section_title "Benchmark & Media Checking Tools"
        echo -e "${CYAN}Collection of useful online benchmarking and testing tools:${RESET}"
        echo
        echo -e "   ── ${YELLOW}Full Benchmark Tools${RESET} ──────────────────────────────"        
        
        echo "   1) YABS (Yet Another Benchmark Script)"
        echo "   2) Bench.sh (Full System Benchmark)"
        echo "   3) spiritLHLS/ecs Full Check (bash.spiritlhl.net/ecs)"
        
        echo -e "   ── ${YELLOW}Media Checking Tools${RESET} ─────────────────────────"
        
        echo "   5) BackBone Check 1 (ludashi2020/backtrace)"
        echo "   6) BackBone Check 2 (route.f2k.pub)"
        
        echo "   7) Check Media 1 (Check.Unlock.Media)"
        echo "   8) Check Media 2 (Media.Check.Place)"
        echo "   9) Check Media Quality (Check.Place)"
        
        echo -e "   ─────────────────────────────────────────────────"		
        echo "   10) Check System Detailed Information"
        
        echo -e "   ── ${YELLOW}SpeedTest Tools${RESET} ─────────────────────────"
        
        echo "   11) Speedtest - Ookla Speedtest CLI"
        echo "   12) Speedtest - Libre (Multi Country)"
        echo "   13) Proxy Region & Speed Test"
        echo "   14) Simple Download Test"
        echo "   15) Multi-Ping Test (fping)"
        
        echo
        echo "   0) Back to Main Menu"
        echo
        
        read -rp "   Choose option [0-15]: " choice
        case $choice in		
            1) run_yabs; pause ;;
            2) run_generic_command \
                "Bench.sh" \
                "interactive" \
                "wget -qO- bench.sh | bash" \
                "Classic interactive system benchmark" \
                "bench.sh";
                pause ;;
            3)  run_generic_command \
                "spiritLHLS/ecs Check" \
                "exec" \
                "bash <(wget -qO- bash.spiritlhl.net/ecs) -en" \
                "VPS Fusion Monster Server Test Script" \
                "bash.spiritlhl.net/ecs"; pause ;;
            5) run_generic_command \
                "BackBone Check 1" \
                "interactive" \
                "curl -sSf https://raw.githubusercontent.com/ludashi2020/backtrace/main/install.sh | bash" \
                "Interactive backbone connectivity check script" \
                "https://raw.githubusercontent.com/ludashi2020/backtrace/main/install.sh";
                pause ;;
            6) run_generic_command \
                "BackBone Check 2" \
                "interactive" \
                "wget -q route.f2k.pub -O route && bash route && rm -f route" \
                "Interactive backbone connectivity check script" \
                "route.f2k.pub";
                pause ;;
            7) run_generic_command \
                "Media Check 1 (unlock.media)" \
                "interactive" \
                "bash <(curl -L -s check.unlock.media) -E en" \
                "Interactive media unlock status check" \
                "check.unlock.media";
                pause ;;			
            8) run_generic_command \
                "Media Check 2 (Media.Check.Place)" \
                "interactive" \
                "bash <(curl -sL Media.Check.Place) -E en" \
                "Interactive media unlock status check" \
                "Media.Check.Place";
                pause ;;		
            9) run_generic_command \
                "Media Quality Check" \
                "interactive" \
                "bash <(curl -Ls Check.Place) -E" \
                "Interactive media streaming quality check" \
                "Check.Place";
                pause ;;			
            10) run_generic_command \
                "Check System Detailed Information" \
                "direct" \
                "wget -qO - https://raw.github.com/tdulcet/Linux-System-Information/master/info.sh | bash -s" \
                "Non-interactive system information check script" \
                "https://raw.github.com/tdulcet/Linux-System-Information/master/info.sh";
                pause ;;
            11) run_speedtest || true; pause ;;
            12)  run_generic_command \
                "Run Libre SpeedTest" \
                "exec" \
                "curl -sSL bench.sh | bash" \
                "Libre SpeedTest script" \
                "N/A"; pause ;;
            13) run_proxy_speedtest; pause ;;
            14) run_download_test; pause ;;
            15) run_multi_ping_test; pause ;;
            0) return ;;
            *) log_warn "Invalid choice"; pause ;;
        esac
    done
}

run_generic_command() {
    local command_name="$1"
    local command_type="$2"
    local command="$3"
    local description="$4"
    local source_info="$5"
    
    section_title "$command_name"
    
    if [[ -n "$description" ]]; then
        echo -e "${YELLOW}Note: $description${RESET}"
    fi
    
    if [[ -n "$source_info" ]]; then
        echo -e "${YELLOW}Source: $source_info${RESET}"
    fi
    
    echo -e "${YELLOW}Command: $command${RESET}"
    echo
    
    if [[ "$command_type" == "exec" ]]; then
        echo -e "${RED}Note: This will exit this menu and run the external script directly.${RESET}"		
    fi
    
    read -rp "   Are you sure you want to continue? (y/N): " confirm
    [[ $confirm =~ ^[Yy]$ ]] || { log_warn "Cancelled"; return 1; }
    
    log_info "Running $command_name..."
    echo -e "${CYAN}Executing: $command${RESET}"
    echo
    
    local exit_code=0
    
    case "$command_type" in
        "direct")
            eval "$command"
            exit_code=$?
            ;;
        "pipe")
            bash -c "$command"
            exit_code=$?
            ;;
        "eval")
            eval "$command"
            exit_code=$?
            ;;
        "interactive")
            log_info "Running interactive command. Use Ctrl+C to exit."
            echo -e "${CYAN}════════════════════════════════════════════════════════════════════${RESET}"
            eval "$command"
            exit_code=$?
            echo -e "${CYAN}════════════════════════════════════════════════════════════════════${RESET}"
            ;;
        "exec")
            log_info "Exiting menu and executing: $command"
            exec bash -c "$command"
            ;;
        *)
            log_error "Unknown command type: $command_type"
            return 1
            ;;
    esac
    
    if [[ $exit_code -eq 0 ]] || [[ $exit_code -eq 130 ]] || [[ $exit_code -eq 143 ]]; then
        log_ok "$command_name completed"
        return 0
    else
        log_error "$command_name failed (exit code: $exit_code)"
        return $exit_code
    fi
}

run_yabs() {
    section_title "Running YABS (Yet Another Benchmark Script)"
    
    echo "   Select benchmark options:"
    echo "   1) Full YABS (default)"
    echo "   2) YABS without Geekbench"
    echo "   3) YABS without disk test"
    echo "   4) Custom flags"
    echo "   0) Cancel"
    echo
    
    read -rp "   Choose option [0-4]: " yabs_choice
    
    [[ "$yabs_choice" == "0" ]] && { log_warn "Cancelled"; return 1; }
    
    local yabs_flags=""
    case $yabs_choice in
        1) yabs_flags="" ;;
        2) yabs_flags="-i" ;;
        3) yabs_flags="-d" ;;
        4)
            echo "   Available flags:"
            echo "   -i : skip Geekbench system performance test"
            echo "   -d : skip fio disk performance test"
            echo "   -r : skip speedtest network performance test"
            echo "   -w : skip WireGuard network stack test"
            echo "   Example: -id (skip both Geekbench and disk test)"
            read -rp "   Enter flags (without dash): " custom_flags
            [[ -n "$custom_flags" ]] && yabs_flags="-$custom_flags"
            ;;
        *) log_warn "Invalid choice"; return 1 ;;
    esac
    
    run_generic_command \
        "YABS Benchmark" \
        "interactive" \
        "curl -sL yabs.sh | bash $yabs_flags" \
        "Interactive comprehensive system testing" \
        "yabs.sh"
}

execute_speedtest() {
    local test_name="$1"
    local speedtest_cmd="$2"
    local target_info="${3:-Automatic Optimal}"
    local log_file="${SSE_SPEEDTEST_LOG_FILE:-/root/speedtest.log}"
    
    mkdir -p "$(dirname "$log_file")" 2>/dev/null || true
    
    section_title "$test_name"
    echo -e "${YELLOW}Target:   $target_info${RESET}"
    echo -e "${YELLOW}Command:  $speedtest_cmd${RESET}"
    echo -e "${YELLOW}Log File: $log_file${RESET}"
    echo
    
    read -rp "   Proceed with this speedtest? (y/N): " confirm
    [[ $confirm =~ ^[Yy]$ ]] || { log_warn "Speedtest cancelled"; return 1; }
    
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S %Z')
    
    log_info "Running $test_name..."
    echo -e "${CYAN}════════════════════════════════════════════════════════════════════${RESET}"
    
    local temp_output
    temp_output=$(mktemp)
    
    # Run speedtest interactively, live-stream to terminal, and capture to temp file
    eval "$speedtest_cmd 2>&1" | tee "$temp_output"
    local exit_code=${PIPESTATUS[0]}
    
    echo -e "${CYAN}════════════════════════════════════════════════════════════════════${RESET}"
    
    # Save cleanly formatted history entry to log file
    {
        echo "════════════════════════════════════════════════════════════════════"
        echo "📌 Speedtest:   $test_name"
        echo "📅 Date & Time: $timestamp"
        echo "🎯 Target:      $target_info"
        echo "⚙️  Command:     $speedtest_cmd"
        echo "────────────────────────────────────────────────────────────────────"
        if [[ -f "$temp_output" ]]; then
            sed -E "s/\x1B\[[0-9;]*[a-zA-Z]//g" "$temp_output" | tr -d '\r'
            rm -f "$temp_output"
        fi
        echo "════════════════════════════════════════════════════════════════════"
        echo
    } >> "$log_file"
    
    if [[ $exit_code -eq 0 ]]; then
        log_ok "Speedtest completed successfully!"
        log_ok "Results saved to: $log_file"
    else
        log_warn "Speedtest finished with exit code $exit_code"
        log_info "Check log file for details: $log_file"
    fi
    
    return $exit_code
}

view_speedtest_history() {
    local log_file="${SSE_SPEEDTEST_LOG_FILE:-/root/speedtest.log}"
    section_title "Speedtest History"
    
    if [[ -f "$log_file" && -s "$log_file" ]]; then
        echo -e "${CYAN}Log file: ${log_file}${RESET}"
        echo
        cat "$log_file"
        echo
        read -rp "   Do you want to clear this speedtest history? (y/N): " clear_confirm
        if [[ $clear_confirm =~ ^[Yy]$ ]]; then
            > "$log_file"
            log_ok "Speedtest history cleared"
        fi
    else
        log_warn "No speedtest history found at $log_file"
    fi
}

run_speedtest() {
    section_title "Running Speedtest (Official Ookla CLI)"
    
    if ! is_ookla_speedtest; then
        log_info "Official Ookla Speedtest CLI not detected. Installing..."
        install_ookla_speedtest || {
            log_error "Could not install official Ookla Speedtest CLI"
            return 1
        }
    fi
    
    echo "   Speedtest options:"
    echo "   1) Automatic optimal server (Default)"
    echo "   2) List nearest servers and choose Server ID"
    echo "   3) Test with specific Server ID"
    echo "   4) Test with specific Server Host"
    echo "   5) View Speedtest History (/root/speedtest.log)"
    echo "   6) Reinstall / Update Official Ookla Speedtest CLI"
    echo "   0) Cancel"
    echo
    
    read -rp "   Choose option [0-6]: " speed_choice
    
    [[ "$speed_choice" == "0" ]] && { log_warn "Cancelled"; return 0; }
    
    case $speed_choice in
        1) 
            execute_speedtest \
                "Speedtest (Auto Optimal Server)" \
                "speedtest --accept-license --accept-gdpr" \
                "Automatic Optimal Server"
            ;;
        2) 
            log_info "Fetching nearest servers..."
            speedtest -L --accept-license --accept-gdpr
            echo
            read -rp "   Enter Server ID: " server_id
            if [[ -n "$server_id" ]]; then
                execute_speedtest \
                    "Speedtest (Server ID: $server_id)" \
                    "speedtest -s $server_id --accept-license --accept-gdpr" \
                    "Server ID: $server_id"
            fi
            ;;
        3)
            read -rp "   Enter Server ID: " server_id
            if [[ -n "$server_id" ]]; then
                execute_speedtest \
                    "Speedtest (Server ID: $server_id)" \
                    "speedtest -s $server_id --accept-license --accept-gdpr" \
                    "Server ID: $server_id"
            fi
            ;;
        4)
            read -rp "   Enter Server Host (e.g. speedtest.example.com:8080): " server_host
            if [[ -n "$server_host" ]]; then
                execute_speedtest \
                    "Speedtest (Host: $server_host)" \
                    "speedtest -o $server_host --accept-license --accept-gdpr" \
                    "Server Host: $server_host"
            fi
            ;;
        5)
            view_speedtest_history
            ;;
        6)
            install_ookla_speedtest || return 1
            ;;
        *) log_warn "Invalid choice"; return 1 ;;
    esac
}

parse_proxy_entry() {
    local raw="$1"
    local default_proto="$2"
    local proto="$default_proto" rest="" host="" auth=""

    raw="${raw#"${raw%%[![:space:]]*}"}"
    raw="${raw%"${raw##*[![:space:]]}"}"

    if [[ "$raw" =~ ^(socks5h|socks5|socks4a|socks4|https|http)://(.+)$ ]]; then
        proto="${BASH_REMATCH[1]}"
        rest="${BASH_REMATCH[2]}"
    else
        rest="$raw"
    fi

    if [[ "$rest" == *@* ]]; then
        auth="${rest%@*}"
        host="${rest##*@}"
    else
        local p1="" p2="" p3="" p4=""
        IFS=: read -r p1 p2 p3 p4 <<< "$rest"
        if [[ -n "$p3" || -n "$p4" ]]; then
            host="${p1}:${p2}"
            auth="${p3}:${p4}"
        else
            host="${p1}:${p2}"
            auth=""
        fi
    fi

    echo "${proto}://${host}|${auth}|${host}"
}

query_proxy_region_service() {
    local service="$1"
    local proxy_url="$2"
    local auth="$3"
    local url="" jq_expr=""

    case "$service" in
        ipinfo)
            url="https://ipinfo.io/json"
            jq_expr='[.ip,.country,.city,.org]'
            ;;
        ipwhois)
            url="https://ipwho.is/"
            jq_expr='[.ip,.country_code,.city,.connection.isp]'
            ;;
        ip-api)
            url="http://ip-api.com/json"
            jq_expr='[.query,.countryCode,.city,.as]'
            ;;
        cloudflare)
            url="https://www.cloudflare.com/cdn-cgi/trace"
            jq_expr=""
            ;;
    esac

    local curl_args=(-fsSL --connect-timeout 10 --max-time 15 -x "$proxy_url")
    if [[ -n "$auth" ]]; then
        curl_args+=(-U "$auth")
    fi

    local resp="" err_file rc=0
    err_file=$(mktemp)
    resp=$(curl "${curl_args[@]}" "$url" 2>"$err_file") || rc=$?
    local err_msg=""
    if [[ -s "$err_file" ]]; then
        err_msg=$(head -n1 "$err_file" | tr -d '\r' | sed 's/curl: ([0-9]*) *//')
    fi
    rm -f "$err_file"

    if [[ $rc -ne 0 ]] || [[ -z "$resp" ]]; then
        echo "ERR|${err_msg:-curl exit $rc}"
        return 1
    fi

    resp=$(printf '%s' "$resp" | tr -d '\r')
    local val=""
    if [[ "$service" == "cloudflare" ]]; then
        val=$(printf '%s\n' "$resp" | awk -F= '/^ip=/{ip=$2}/^loc=/{loc=$2}/^colo=/{colo=$2}END{if(ip!="") printf "%s\t%s\t-\tCDN: %s",ip,loc,colo}')
    else
        val=$(printf '%s' "$resp" | jq -er "$jq_expr | map(if . == null or . == \"\" then \"-\" else tostring end) | @tsv" 2>/dev/null || true)
    fi

    if [[ -n "$val" ]]; then
        echo "OK|${val}"
        return 0
    else
        echo "ERR|parse error"
        return 1
    fi
}

run_proxy_speedtest() {
    section_title "Proxy Region & Speed Test"

    ensure_command "curl" "curl"
    ensure_command "jq" "jq"

    local proxy_type download_mb size_bytes

    echo
    echo -e "${GRAY}   Supported formats: user:pass@host:port | ip:port:user:pass | host:port${RESET}"
    echo -e "${GRAY}   Optional prefix:   socks5h:// | socks5:// | http:// | https://${RESET}"
    read -rp "   Default protocol [socks5h/http] (default: socks5h): " proxy_type
    proxy_type="${proxy_type:-socks5h}"

    read -rp "   Download test size in MB (default: 50, 0 = region only): " download_mb
    download_mb="${download_mb:-50}"
    if [[ ! "$download_mb" =~ ^[0-9]+$ ]]; then
        log_warn "Invalid size entered, using 50 MB"
        download_mb=50
    fi
    size_bytes=$((download_mb * 1000000))

    echo
    echo -e "${CYAN}   Enter proxy/proxies (space, comma, or one per line; finish with Ctrl-D):${RESET}"
    local raw_input=""
    raw_input=$(cat || true)

    local normalized
    normalized=$(printf '%s' "$raw_input" | tr ',' ' ' | tr '\r' ' ' | tr '\n' ' ')
    local proxies=()
    read -r -a proxies <<< "$normalized"

    if [[ ${#proxies[@]} -eq 0 ]]; then
        log_warn "No proxy entered. Cancelled."
        return 0
    fi

    local services=("ipinfo" "ipwhois" "ip-api" "cloudflare")
    local test_url="https://speed.cloudflare.com/__down?bytes=${size_bytes}"
    local tmp_dir
    tmp_dir=$(mktemp -d)
    trap 'rm -rf "$tmp_dir"; trap - RETURN' RETURN

    local proxy_urls=() proxy_auths=() proxy_hosts=()
    local entry parsed proxy_url auth host
    for entry in "${proxies[@]}"; do
        parsed=$(parse_proxy_entry "$entry" "$proxy_type")
        IFS='|' read -r proxy_url auth host <<< "$parsed"
        proxy_urls+=("$proxy_url")
        proxy_auths+=("$auth")
        proxy_hosts+=("$host")
    done

    # ===== Phase 1: Parallel Region Checks (all 4 services per proxy) =====
    sub_section "PROXY REGION CHECK (${#proxies[@]} proxy(ies), 4 services in parallel)"
    echo -e "${GRAY}   Fetching region data from ipinfo, ipwhois, ip-api, cloudflare...${RESET}"

    local i svc
    for (( i=0; i<${#proxies[@]}; i++ )); do
        for svc in "${services[@]}"; do
            (
                query_proxy_region_service "$svc" "${proxy_urls[$i]}" "${proxy_auths[$i]}" \
                    > "${tmp_dir}/${i}_${svc}.res" 2>/dev/null || true
            ) &
        done
    done
    wait

    local ip_len=2 cc_len=7 city_len=4 asn_len=9
    local proxy_region_rows=() proxy_match_labels=() proxy_match_colors=()
    local agree_count=0 mismatch_count=0 region_fail_count=0

    for (( i=0; i<${#proxies[@]}; i++ )); do
        local countries_seen="" ok_for_proxy=0
        local res state payload ip cc city asn status_str
        for svc in "${services[@]}"; do
            res=""
            [[ -f "${tmp_dir}/${i}_${svc}.res" ]] && res=$(cat "${tmp_dir}/${i}_${svc}.res")
            if [[ -z "$res" ]]; then
                state="ERR"; payload="no response"
            else
                state="${res%%|*}"
                payload="${res#*|}"
            fi

            if [[ "$state" == "OK" ]]; then
                IFS=$'\t' read -r ip cc city asn <<< "$payload"
                status_str="OK"
                ok_for_proxy=$((ok_for_proxy + 1))
                if [[ -n "$cc" && "$cc" != "-" ]]; then
                    if [[ ",${countries_seen}," != *",${cc},"* ]]; then
                        countries_seen="${countries_seen:+${countries_seen}, }${cc}"
                    fi
                fi
            else
                ip="-"; cc="-"; city="-"; asn="-"
                status_str="FAILED (${payload})"
            fi

            (( ${#ip} > ip_len )) && ip_len=${#ip}
            (( ${#cc} > cc_len )) && cc_len=${#cc}
            (( ${#city} > city_len )) && city_len=${#city}
            (( ${#asn} > asn_len )) && asn_len=${#asn}
            proxy_region_rows+=("${i}|${svc}|${ip}|${cc}|${city}|${asn}|${state}|${status_str}")
        done

        if [[ $ok_for_proxy -eq 0 ]]; then
            proxy_match_labels+=("All failed")
            proxy_match_colors+=("$RED")
            region_fail_count=$((region_fail_count + 1))
        elif [[ "$countries_seen" == *,* ]]; then
            proxy_match_labels+=("Mismatch: ${countries_seen}")
            proxy_match_colors+=("$YELLOW")
            mismatch_count=$((mismatch_count + 1))
        else
            proxy_match_labels+=("All agree: ${countries_seen:-?}")
            proxy_match_colors+=("$GREEN")
            agree_count=$((agree_count + 1))
        fi
    done

    local region_width=$(( 10 + 2 + ip_len + 2 + cc_len + 2 + city_len + 2 + asn_len + 2 + 16 ))
    echo
    printf "${BOLD}%-10s  %-${ip_len}s  %-${cc_len}s  %-${city_len}s  %-${asn_len}s  %s${RESET}\n" \
        "SERVICE" "IP" "COUNTRY" "CITY" "ASN / ISP" "STATUS"

    local r_idx row color
    for (( i=0; i<${#proxies[@]}; i++ )); do
        local label=" ${proxy_hosts[$i]} (${proxy_match_labels[$i]}) "
        local label_len=${#label}
        local side=$(( (region_width - label_len) / 2 ))
        (( side < 3 )) && side=3
        local right_side=$(( region_width - label_len - side ))
        (( right_side < 3 )) && right_side=3

        printf "${CYAN}%s${RESET}${proxy_match_colors[$i]}${BOLD}%s${RESET}${CYAN}%s${RESET}\n" \
            "$(printf '%*s' "$side" '' | tr ' ' '-')" \
            "$label" \
            "$(printf '%*s' "$right_side" '' | tr ' ' '-')"

        for row in "${proxy_region_rows[@]}"; do
            IFS='|' read -r r_idx svc ip cc city asn state status_str <<< "$row"
            [[ "$r_idx" != "$i" ]] && continue
            if [[ "$state" == "OK" ]]; then
                color="$GREEN"
            else
                color="$RED"
            fi
            printf "%-10s  %-${ip_len}s  %-${cc_len}s  %-${city_len}s  %-${asn_len}s  ${color}%s${RESET}\n" \
                "$svc" "$ip" "$cc" "$city" "$asn" "$status_str"
        done
    done
    printf '%*s\n' "$region_width" '' | tr ' ' '-'

    # ===== Phase 2: Sequential Download Speed Tests =====
    local dl_ok_count=0
    if [[ "$download_mb" -gt 0 ]]; then
        sub_section "DOWNLOAD SPEED TEST (${download_mb} MB)"
        local dl_rows=()
        local host_len=5 dl_len=10 ttfb_len=6 time_len=6 speed_len=9 mbps_len=11

        for (( i=0; i<${#proxies[@]}; i++ )); do
            host="${proxy_hosts[$i]}"
            echo -e "   ${CYAN}[$((i + 1))/${#proxies[@]}]${RESET} Testing download speed for ${host}..."

            local dl_args=(-fsS --connect-timeout 10 --max-time 120 -x "${proxy_urls[$i]}" -L -o /dev/null
                -w "%{size_download} %{time_starttransfer} %{time_total} %{speed_download}")
            [[ -n "${proxy_auths[$i]}" ]] && dl_args+=(-U "${proxy_auths[$i]}")

            local metrics="" dl_size="-" dl_ttfb="-" dl_time="-" dl_speed="-" dl_mbps="-" dl_status="FAILED"
            if metrics=$(curl "${dl_args[@]}" "$test_url" 2>/dev/null) && [[ -n "$metrics" ]]; then
                local bytes ttfb elapsed bps
                read -r bytes ttfb elapsed bps <<< "$metrics"
                dl_size=$(awk -v b="$bytes" 'BEGIN { printf "%.2f MB", b / 1000000 }')
                dl_ttfb=$(awk -v t="$ttfb" 'BEGIN { printf "%.2fs", t }')
                dl_time=$(awk -v t="$elapsed" 'BEGIN { printf "%.2fs", t }')
                dl_speed=$(awk -v b="$bps" 'BEGIN { printf "%.2f MB/s", b / 1048576 }')
                dl_mbps=$(awk -v b="$bps" 'BEGIN { printf "%.2f Mbps", (b * 8) / 1000000 }')
                dl_status="OK"
                dl_ok_count=$((dl_ok_count + 1))
            fi

            (( ${#host} > host_len )) && host_len=${#host}
            (( ${#dl_size} > dl_len )) && dl_len=${#dl_size}
            (( ${#dl_ttfb} > ttfb_len )) && ttfb_len=${#dl_ttfb}
            (( ${#dl_time} > time_len )) && time_len=${#dl_time}
            (( ${#dl_speed} > speed_len )) && speed_len=${#dl_speed}
            (( ${#dl_mbps} > mbps_len )) && mbps_len=${#dl_mbps}

            dl_rows+=("${host}|${dl_size}|${dl_ttfb}|${dl_time}|${dl_speed}|${dl_mbps}|${dl_status}")
        done

        local dl_width=$(( host_len + 2 + dl_len + 2 + ttfb_len + 2 + time_len + 2 + speed_len + 2 + mbps_len + 2 + 6 ))
        echo
        printf "${BOLD}%-${host_len}s  %-${dl_len}s  %-${ttfb_len}s  %-${time_len}s  %-${speed_len}s  %-${mbps_len}s  %s${RESET}\n" \
            "PROXY" "DOWNLOADED" "TTFB" "TIME" "AVG SPEED" "MBPS" "STATUS"
        printf '%*s\n' "$dl_width" '' | tr ' ' '-'

        for row in "${dl_rows[@]}"; do
            IFS='|' read -r host dl_size dl_ttfb dl_time dl_speed dl_mbps dl_status <<< "$row"
            if [[ "$dl_status" == "OK" ]]; then
                color="$GREEN"
            else
                color="$RED"
            fi
            printf "%-${host_len}s  %-${dl_len}s  %-${ttfb_len}s  %-${time_len}s  %-${speed_len}s  %-${mbps_len}s  ${color}%s${RESET}\n" \
                "$host" "$dl_size" "$dl_ttfb" "$dl_time" "$dl_speed" "$dl_mbps" "$dl_status"
        done
        printf '%*s\n' "$dl_width" '' | tr ' ' '-'
    fi

    echo
    if [[ "$download_mb" -gt 0 ]]; then
        printf "Total: %d | ${GREEN}All Agree: %d${RESET} | ${YELLOW}Mismatch: %d${RESET} | ${RED}Region Failed: %d${RESET} | Download OK: %d/%d\n\n" \
            "${#proxies[@]}" "$agree_count" "$mismatch_count" "$region_fail_count" "$dl_ok_count" "${#proxies[@]}"
    else
        printf "Total: %d | ${GREEN}All Agree: %d${RESET} | ${YELLOW}Mismatch: %d${RESET} | ${RED}Region Failed: %d${RESET}\n\n" \
            "${#proxies[@]}" "$agree_count" "$mismatch_count" "$region_fail_count"
    fi
    log_ok "Proxy check completed"
}

run_download_test() {
    section_title "Simple Download Test"

    ensure_command "curl" "curl"

    echo
    echo "   Select test size:"
    echo "   1) 10 MB"
    echo "   2) 50 MB (Default)"
    echo "   3) 100 MB"
    echo "   4) 500 MB"
    echo "   0) Cancel"
    echo
    read -rp "   Choose size [0-4]: " size_choice
    size_choice="${size_choice:-2}"

    local size_mb=50
    case "$size_choice" in
        1) size_mb=10 ;;
        2) size_mb=50 ;;
        3) size_mb=100 ;;
        4) size_mb=500 ;;
        0) log_warn "Download test cancelled"; return 0 ;;
        *) log_warn "Invalid choice, using 50 MB"; size_mb=50 ;;
    esac

    echo
    echo "   Select test source:"
    echo "   1) Cloudflare CDN (Default - exact ${size_mb} MB)"
    echo "   2) Hetzner Germany (100 MB file)"
    echo "   3) Hetzner Finland (100 MB file)"
    echo "   4) CacheFly (100 MB file)"
    echo "   5) Custom URL"
    echo
    read -rp "   Choose source [1-5]: " source_choice
    source_choice="${source_choice:-1}"

    local test_url="" label=""
    case "$source_choice" in
        1)
            test_url="https://speed.cloudflare.com/__down?bytes=$((size_mb * 1000000))"
            label="Cloudflare CDN (${size_mb} MB)"
            ;;
        2)
            test_url="https://fsn1-speed.hetzner.com/100MB.bin"
            label="Hetzner Germany (100 MB)"
            ;;
        3)
            test_url="https://hel1-speed.hetzner.com/100MB.bin"
            label="Hetzner Finland (100 MB)"
            ;;
        4)
            test_url="https://cachefly.cachefly.net/100mb.test"
            label="CacheFly (100 MB)"
            ;;
        5)
            read -rp "   Enter download URL: " test_url
            if [[ -z "$test_url" ]]; then
                log_warn "No URL entered. Cancelled."
                return 0
            fi
            label="Custom URL"
            ;;
        *)
            test_url="https://speed.cloudflare.com/__down?bytes=$((size_mb * 1000000))"
            label="Cloudflare CDN (${size_mb} MB)"
            ;;
    esac

    echo
    read -rp "   IP version [auto/4/6] (default: auto): " ip_ver
    local ip_flag=()
    case "$ip_ver" in
        4) ip_flag=(-4) ;;
        6) ip_flag=(-6) ;;
    esac

    sub_section "Downloading from ${label}"
    echo -e "   ${GRAY}URL: ${test_url}${RESET}"
    echo

    local metrics=""
    if metrics=$(curl "${ip_flag[@]}" -L --progress-bar -o /dev/null \
        -w "%{size_download} %{time_starttransfer} %{time_total} %{speed_download} %{remote_ip}" \
        "$test_url"); then
        local bytes ttfb elapsed bps remote_ip mb_s mbps
        read -r bytes ttfb elapsed bps remote_ip <<< "$metrics"
        mb_s=$(awk -v b="$bps" 'BEGIN { printf "%.2f", b / 1048576 }')
        mbps=$(awk -v b="$bps" 'BEGIN { printf "%.2f", (b * 8) / 1000000 }')
        echo
        echo -e "   ${GREEN}Remote IP:${RESET}  ${remote_ip}"
        echo -e "   ${GREEN}Downloaded:${RESET} $(awk -v b="$bytes" 'BEGIN { printf "%.2f MB", b / 1000000 }')"
        echo -e "   ${GREEN}TTFB:${RESET}       ${ttfb}s"
        echo -e "   ${GREEN}Time:${RESET}       ${elapsed}s"
        echo -e "   ${GREEN}Avg Speed:${RESET}  ${BOLD}${mb_s} MB/s${RESET} (${mbps} Mbps)"
        log_ok "Download test completed"
    else
        log_error "Download test failed"
    fi
}

run_multi_ping_test() {
    section_title "Multi-Ping Test (fping)"

    ensure_command "fping" "fping"

    local count
    echo
    read -rp "   Ping count per host (default: 4): " count
    count="${count:-4}"
    if [[ ! "$count" =~ ^[0-9]+$ ]] || [[ "$count" -le 0 ]]; then
        log_warn "Invalid count entered, using 4"
        count=4
    fi

    echo
    echo -e "${CYAN}   Enter IPs/domains (space, comma, or one per line; finish with Ctrl-D):${RESET}"
    local raw_targets=""
    raw_targets=$(cat || true)

    local normalized
    normalized=$(echo "$raw_targets" | tr ',' ' ' | tr '\n' ' ')
    local targets=()
    read -r -a targets <<< "$normalized"

    if [[ ${#targets[@]} -eq 0 ]]; then
        log_warn "No targets entered. Cancelled."
        return 0
    fi

    sub_section "Running fping (-c ${count}) on ${#targets[@]} target(s)"
    echo

    local raw_out
    raw_out=$(fping -q -c "$count" "${targets[@]}" 2>&1 || true)

    local rows=()
    local host stats xmt rcv loss min_ms avg_ms max_ms max_host_len=4
    local unparsed=()

    while IFS= read -r line; do
        [[ -z "$line" ]] && continue
        if [[ "$line" == *": xmt/rcv/%loss ="* ]]; then
            host="${line%% : *}"
            stats="${line#* : }"

            xmt=$(sed -nE 's/.*xmt\/rcv\/%loss = ([0-9]+)\/([0-9]+)\/([0-9]+%).*/\1/p' <<< "$stats")
            rcv=$(sed -nE 's/.*xmt\/rcv\/%loss = ([0-9]+)\/([0-9]+)\/([0-9]+%).*/\2/p' <<< "$stats")
            loss=$(sed -nE 's/.*xmt\/rcv\/%loss = ([0-9]+)\/([0-9]+)\/([0-9]+%).*/\3/p' <<< "$stats")

            if [[ "$stats" == *"min/avg/max ="* ]]; then
                min_ms=$(sed -nE 's/.*min\/avg\/max = ([0-9.]+)\/([0-9.]+)\/([0-9.]+).*/\1/p' <<< "$stats")
                avg_ms=$(sed -nE 's/.*min\/avg\/max = ([0-9.]+)\/([0-9.]+)\/([0-9.]+).*/\2/p' <<< "$stats")
                max_ms=$(sed -nE 's/.*min\/avg\/max = ([0-9.]+)\/([0-9.]+)\/([0-9.]+).*/\3/p' <<< "$stats")
            else
                min_ms="-"
                avg_ms="-"
                max_ms="-"
            fi

            (( ${#host} > max_host_len )) && max_host_len=${#host}
            rows+=("${host}|${xmt}|${rcv}|${loss}|${min_ms}|${avg_ms}|${max_ms}")
        else
            unparsed+=("$line")
        fi
    done <<< "$raw_out"

    if [[ ${#rows[@]} -eq 0 ]]; then
        echo "$raw_out"
        echo
        log_warn "Could not parse fping output into a table"
        return 0
    fi

    local table_width=$(( max_host_len + 49 ))
    printf "${BOLD}%-${max_host_len}s  %4s  %4s  %6s  %8s  %8s  %8s${RESET}\n" \
        "HOST" "XMT" "RCV" "LOSS" "MIN (ms)" "AVG (ms)" "MAX (ms)"
    printf '%*s\n' "$table_width" '' | tr ' ' '-'

    local row loss_num loss_color
    for row in "${rows[@]}"; do
        IFS='|' read -r host xmt rcv loss min_ms avg_ms max_ms <<< "$row"
        loss_num="${loss%%%}"
        if [[ "$loss_num" == "0" ]]; then
            loss_color="$GREEN"
        elif [[ "$loss_num" == "100" ]]; then
            loss_color="$RED"
        else
            loss_color="$YELLOW"
        fi

        printf "%-${max_host_len}s  %4s  %4s  ${loss_color}%6s${RESET}  %8s  %8s  %8s\n" \
            "$host" "$xmt" "$rcv" "$loss" "$min_ms" "$avg_ms" "$max_ms"
    done

    printf '%*s\n' "$table_width" '' | tr ' ' '-'

    if [[ ${#unparsed[@]} -gt 0 ]]; then
        echo
        log_warn "Other output:"
        printf '   %s\n' "${unparsed[@]}"
    fi

    echo
    log_ok "Multi-ping test completed"
}
