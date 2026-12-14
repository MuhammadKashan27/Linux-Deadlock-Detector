
#!/bin/bash

processes=()
resources=()
available=()
allocation=()
request=()

add_process() {
    read -rp "Enter process name (e.g. P1): " name

    for p in "${processes[@]}"; do
        if [[ "$p" == "$name" ]]; then
            echo "Process already exists!"
            return
        fi
    done

    processes+=("$name")

    local m=${#resources[@]}

    for ((j=0; j<m; j++)); do
        allocation+=("0")
        request+=("0")
    done

    echo "Process $name added."
}

add_resource() {
    read -rp "Enter resource name (e.g. R1): " name

    for r in "${resources[@]}"; do
        if [[ "$r" == "$name" ]]; then
            echo "Resource already exists!"
            return
        fi
    done

    read -rp "Enter total instances: " total

    if ! [[ "$total" =~ ^[1-9][0-9]*$ ]]; then
        echo "Invalid instance count!"
        return
    fi

    local old_m=${#resources[@]}
    local n=${#processes[@]}

    resources+=("$name")
    available+=("$total")

    for ((i=n-1; i>=0; i--)); do
        allocation=("${allocation[@]:0:i*old_m}" "0" "${allocation[@]:i*old_m}")
        request=("${request[@]:0:i*old_m}" "0" "${request[@]:i*old_m}")
    done

    echo "Resource $name added with $total instances."
}

allocate_resource() {
    read -rp "Process name: " p
    read -rp "Resource name: " r
    read -rp "Instances to allocate: " amount

    local pi=-1 ri=-1

    for i in "${!processes[@]}"; do
        [[ "${processes[$i]}" == "$p" ]] && pi=$i
    done

    for i in "${!resources[@]}"; do
        [[ "${resources[$i]}" == "$r" ]] && ri=$i
    done

    if (( pi < 0 || ri < 0 )) || ! [[ "$amount" =~ ^[1-9][0-9]*$ ]]; then
        echo "Invalid process, resource or amount!"
        return
    fi

    local m=${#resources[@]}
    local index=$((pi*m+ri))

    if (( amount > available[ri] )); then
        echo "Not enough available instances!"
        return
    fi

    available[ri]=$((available[ri]-amount))
    allocation[index]=$((allocation[index]+amount))

    echo "Resource allocated successfully."
}

request_resource() {
    read -rp "Process name: " p
    read -rp "Resource name: " r
    read -rp "Instances requested: " amount

    local pi=-1 ri=-1

    for i in "${!processes[@]}"; do
        [[ "${processes[$i]}" == "$p" ]] && pi=$i
    done

    for i in "${!resources[@]}"; do
        [[ "${resources[$i]}" == "$r" ]] && ri=$i
    done

    if (( pi < 0 || ri < 0 )) || ! [[ "$amount" =~ ^[1-9][0-9]*$ ]]; then
        echo "Invalid process, resource or amount!"
        return
    fi

    local index=$((${pi}*${#resources[@]}+ri))

    request[index]=$((request[index]+amount))

    echo "Resource request recorded."
}

show_system_state() {
    local n=${#processes[@]}
    local m=${#resources[@]}

    echo
    echo "========== SYSTEM STATE =========="

    echo "Available:"
    for ((j=0; j<m; j++)); do
        echo "${resources[j]}: ${available[j]}"
    done

    echo
    echo "Process Allocation / Request:"

    for ((i=0; i<n; i++)); do
        echo "${processes[i]}"

        for ((j=0; j<m; j++)); do
            index=$((i*m+j))
            echo "  ${resources[j]} | Allocated: ${allocation[index]} | Requested: ${request[index]}"
        done
    done

    echo "=================================="
}
