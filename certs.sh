#!/usr/bin/env bash
#
# certs.sh - SSL/TLS certificate inventory and expiry checker

check_certificates() {
    section_title "Certificate Inventory"

    ensure_command "openssl" "openssl"

    local default_path="/etc/xboard-node"
    local search_path=""
    echo
    read -rp "   Enter certificate directory [${default_path}]: " search_path
    search_path="${search_path//\"/}"
    search_path="${search_path:-$default_path}"

    if [[ ! -d "$search_path" ]]; then
        log_error "Directory does not exist: ${search_path}"
        pause
        return 1
    fi

    search_path=$(realpath "$search_path")

    declare -A seen acme_certs
    local total=0 valid=0 expiring=0 expired=0 duplicates=0 skipped=0
    local now
    now=$(date +%s)

    local file fingerprint node_dir
    # Index certificates stored in ACME directories
    while IFS= read -r -d '' file; do
        fingerprint=$(openssl x509 -in "$file" \
            -noout -fingerprint -sha256 2>/dev/null || true)

        if [[ -n "$fingerprint" ]]; then
            node_dir="${file%%/certs/*}"
            acme_certs["$node_dir:$fingerprint"]=1
        fi
    done < <(
        find "$search_path" -type f \
            -path '*/certs/certificates/*' \
            \( -iname "*.crt" -o -iname "*.pem" \) \
            -print0 2>/dev/null
    )

    echo
    echo -e "${BOLD}${CYAN}Certificate Inventory${RESET}"
    echo "Search: $search_path"
    echo

    local fmt="%-9s %-23s %-6s %-10s %-10s %4s  %-8s %s\n"

    printf "$fmt" "NODE" "SUBJECT" "ISSUER" "ISSUED" "EXPIRY" "DAYS" "METHOD" "STATUS"
    printf '%*s\n' 91 '' | tr ' ' '-'

    local cert_file node out key method subj iss nb na issued expiry expiry_ts days status color
    while IFS= read -r -d '' cert_file; do
        node=$(grep -oE 'node-[0-9]+' <<< "$cert_file" | head -1 || true)
        node="${node:--}"
        node_dir="${cert_file%%/certs/*}"

        out=$(openssl x509 -in "$cert_file" \
            -noout -subject -issuer -dates -fingerprint -sha256 2>/dev/null ||
            openssl x509 -in "$cert_file" -inform DER \
            -noout -subject -issuer -dates -fingerprint -sha256 2>/dev/null || true)

        if [[ -z "$out" ]]; then
            skipped=$((skipped + 1))
            continue
        fi

        fingerprint=$(grep -i 'fingerprint=' <<< "$out" || true)
        key="$node_dir:$fingerprint"

        if [[ -n "${seen[$key]:-}" ]]; then
            duplicates=$((duplicates + 1))
            continue
        fi

        seen["$key"]=1

        # Detect certificate method
        if [[ "$cert_file" != */certs/* ]]; then
            method="Unknown"
        elif [[ -n "${acme_certs[$key]:-}" ]]; then
            method="ACME"
        elif [[ -d "$node_dir/certs/acme" ]]; then
            method="Unknown"
        else
            method="External"
        fi

        subj=$(sed -n 's/^subject=.*CN *= *\([^,]*\).*/\1/p' <<< "$out")
        iss=$(sed -n 's/^issuer=.*CN *= *\([^,]*\).*/\1/p' <<< "$out")

        nb=$(sed -n 's/^notBefore=//p' <<< "$out")
        na=$(sed -n 's/^notAfter=//p' <<< "$out")

        issued=$(date -u -d "$nb" +%F 2>/dev/null || echo "-")
        expiry=$(date -u -d "$na" +%F 2>/dev/null || echo "-")
        expiry_ts=$(date -d "$na" +%s 2>/dev/null || echo 0)
        days=$(( (expiry_ts - now) / 86400 ))

        total=$((total + 1))

        if (( expiry_ts <= now )); then
            status="EXPIRED"
            color="$RED"
            expired=$((expired + 1))
        elif (( expiry_ts - now <= 30 * 86400 )); then
            status="EXPIRING"
            color="$YELLOW"
            expiring=$((expiring + 1))
        else
            status="VALID"
            color="$GREEN"
            valid=$((valid + 1))
        fi

        printf "%-9s %-23s %-6s %-10s %-10s %4d  %-8s ${color}%s${RESET}\n" \
            "$node" "${subj:--}" "${iss:--}" \
            "$issued" "$expiry" "$days" "$method" "$status"

    done < <(
        find "$search_path" -type f \
            \( -iname "*.crt" -o -iname "*.cer" \
            -o -iname "*.pem" -o -iname "*.der" \) \
            -print0 2>/dev/null | sort -zV
    )

    printf '%*s\n' 91 '' | tr ' ' '-'

    printf "Total: %d | ${GREEN}Valid: %d${RESET} | ${YELLOW}Expiring: %d${RESET} | ${RED}Expired: %d${RESET} | ${GRAY}Duplicates: %d | Skipped: %d${RESET}\n\n" \
        "$total" "$valid" "$expiring" "$expired" "$duplicates" "$skipped"

    pause
}
