#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

OUTPUT_FILE=""
OUTPUT_FORMAT=""

usage() {
    echo "Usage: $0 <file.txt|IP> [-o output.json|output.txt]"
    echo "  file.txt : File containing IP addresses (one per line)"
    echo "  IP       : Single IP address"
    echo "  -o       : Output file (optional, .json or .txt)"
    exit 1
}

check_deps() {
    command -v curl >/dev/null 2>&1 || { echo "Error: curl not found"; exit 1; }
    command -v jq >/dev/null 2>&1 || { echo "Error: jq not found"; exit 1; }
}

init_output() {
    if [ "$OUTPUT_FORMAT" = "json" ]; then
        echo "[]" > "$OUTPUT_FILE"
    elif [ "$OUTPUT_FORMAT" = "txt" ]; then
        echo "# Shodan CVE Scan Results - $(date)" > "$OUTPUT_FILE"
        echo "# ======================================" >> "$OUTPUT_FILE"
        echo "" >> "$OUTPUT_FILE"
    fi
}

write_output() {
    local ip=$1
    local hostnames=$2
    local domains=$3
    local ports=$4
    local vulns=$5
    
    if [ "$OUTPUT_FORMAT" = "json" ]; then
        local json_entry=$(jq -n \
            --arg ip "$ip" \
            --arg hostnames "$hostnames" \
            --arg domains "$domains" \
            --arg ports "$ports" \
            --argjson vulns "$(echo "$vulns" | jq -R . | jq -s .)" \
            '{
                ip: $ip,
                hostnames: ($hostnames | split(", ")),
                domains: ($domains | split(", ")),
                ports: ($ports | split(", ")),
                vulnerabilities: $vulns,
                scan_time: (now | strftime("%Y-%m-%d %H:%M:%S"))
            }')
        
        local current=$(cat "$OUTPUT_FILE")
        echo "$current" | jq --argjson new "$json_entry" '. += [$new]' > "$OUTPUT_FILE"
        
    elif [ "$OUTPUT_FORMAT" = "txt" ]; then
        {
            echo "IP: $ip"
            echo "Hostnames: $hostnames"
            echo "Domains: $domains"
            echo "Ports: $ports"
            echo "Vulnerabilities:"
            echo "$vulns" | while read -r cve; do
                echo "  - $cve"
            done
            echo "Scan Time: $(date '+%Y-%m-%d %H:%M:%S')"
            echo "---"
            echo ""
        } >> "$OUTPUT_FILE"
    fi
}

query_ip() {
    local ip=$1
    echo -e "${BLUE}[*]${NC} Scanning: ${YELLOW}$ip${NC}"
    
    response=$(curl -s "https://internetdb.shodan.io/$ip")
    
    if ! echo "$response" | jq empty >/dev/null 2>&1; then
        echo -e "${RED}[!]${NC} Invalid API response"
        return
    fi
    
    hostnames=$(echo "$response" | jq -r '.hostnames[]?' 2>/dev/null | tr '\n' ', ' | sed 's/,$//')
    domains=$(echo "$response" | jq -r '.domains[]?' 2>/dev/null | tr '\n' ', ' | sed 's/,$//')
    ports=$(echo "$response" | jq -r '.ports[]?' 2>/dev/null | tr '\n' ', ' | sed 's/,$//')
    vulns=$(echo "$response" | jq -r '.vulns[]' 2>/dev/null)
    
    [ -z "$hostnames" ] && hostnames="N/A"
    [ -z "$domains" ] && domains="N/A"
    [ -z "$ports" ] && ports="N/A"
    
    echo -e "${CYAN}[i]${NC} Hostnames: ${hostnames}"
    echo -e "${CYAN}[i]${NC} Domains: ${domains}"
    echo -e "${CYAN}[i]${NC} Ports: ${ports}"
    
    if [ -n "$vulns" ]; then
        echo -e "${GREEN}[+]${NC} Vulnerabilities found:"
        echo "$vulns" | while read -r cve; do
            echo -e "    ${RED}→${NC} $cve"
        done
        
        if [ -n "$OUTPUT_FILE" ]; then
            write_output "$ip" "$hostnames" "$domains" "$ports" "$vulns"
            echo -e "${GREEN}[✓]${NC} Saved to $OUTPUT_FILE"
        fi
    else
        echo -e "${YELLOW}[-]${NC} No vulnerabilities"
        sleep 2
    fi
    echo ""
}

check_deps

[ $# -eq 0 ] && usage

input=$1
shift

while [ $# -gt 0 ]; do
    case $1 in
        -o)
            OUTPUT_FILE=$2
            if [[ "$OUTPUT_FILE" == *.json ]]; then
                OUTPUT_FORMAT="json"
            elif [[ "$OUTPUT_FILE" == *.txt ]]; then
                OUTPUT_FORMAT="txt"
            else
                echo "Error: Output file must be .json or .txt"
                exit 1
            fi
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
done

[ -n "$OUTPUT_FILE" ] && init_output

if [ -f "$input" ]; then
    while IFS= read -r ip; do
        [ -z "$ip" ] && continue
        query_ip "$ip"
    done < "$input"
elif [[ $input =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    query_ip "$input"
else
    echo "Error: Invalid input. Provide a valid file or IP address."
    usage
fi

[ -n "$OUTPUT_FILE" ] && echo -e "${GREEN}[✓]${NC} Results saved to: ${YELLOW}$OUTPUT_FILE${NC}"
