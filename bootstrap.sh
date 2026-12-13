#!/bin/bash

set -e

LOG_DIR="./logs"
TIMESTAMP=$(date +"%Y_%m_%d_%H-%M-%S")
LOG_FILE="${LOG_DIR}/ansible_${TIMESTAMP}.log"

export ANSIBLE_LOG_PATH="$LOG_FILE"
mkdir -pv "$LOG_DIR"

VARS_FILE="./roles/proxmox/vars/main.yaml" 

if [[ ! -f "$VARS_FILE" ]]; then
    echo "[-] Error: Variables file '$VARS_FILE' not found!"
    exit 1
fi

AVAILABLE_TEMPLATES=($(grep -E '^[[:space:]]*-[[:space:]]*name:' "$VARS_FILE" | awk '{print $3}'))

if [[ ${#AVAILABLE_TEMPLATES[@]} -eq 0 ]]; then
    echo "[-] Error: No templates found in '$VARS_FILE'."
    exit 1
fi

echo ""
echo "============================================="
echo "    Proxmox Template Deployment Selection    "
echo "============================================="
echo "0) all"

for i in "${!AVAILABLE_TEMPLATES[@]}"; do
    printf "%d) %s\n" "$((i + 1))" "${AVAILABLE_TEMPLATES[$i]}"
done
echo "============================================="

read -p "Select templates by number (e.g., 1 3 4) or 0 for all: " USER_INPUT

TARGETS=""

if [[ -z "$USER_INPUT" ]]; then
    echo "[-] Error: No input provided. Aborting."
    exit 1
fi

if [[ "$USER_INPUT" == "0" || "${USER_INPUT,,}" == "all" ]]; then
    TARGETS="all"
else
    read -ra SELECTED_NUMBERS <<< "$USER_INPUT"
    SELECTED_NAMES=()

    for num in "${SELECTED_NUMBERS[@]}"; do
        if [[ "$num" =~ ^[0-9]+$ ]] && (( num > 0 && num <= ${#AVAILABLE_TEMPLATES[@]} )); then
            SELECTED_NAMES+=("${AVAILABLE_TEMPLATES[$((num - 1))]}")
        else
            echo "[-] Error: Invalid selection '$num'. Please enter valid numbers."
            exit 1
        fi
    done
    
    TARGETS=$(IFS=, ; echo "${SELECTED_NAMES[*]}")
fi

echo "[+] Selected targets: $TARGETS"
echo "[+] Starting automated deployment..."
echo ""

ansible-playbook -vv playbook.yaml --ask-vault-pass -e "proxmox_target='$TARGETS'" "$@"