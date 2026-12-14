
#!/bin/bash

detect_deadlock() {
    local n=${#processes[@]}
    local m=${#resources[@]}

    local work=("${available[@]}")
    local finish=()

    for ((i=0; i<n; i++)); do
        finish[$i]=false
    done

    local changed=true

    while [[ "$changed" == true ]]; do
        changed=false

        for ((i=0; i<n; i++)); do
            [[ "${finish[$i]}" == true ]] && continue

            local possible=true

            for ((j=0; j<m; j++)); do
                if (( request[i*m+j] > work[j] )); then
                    possible=false
                    break
                fi
            done

            if [[ "$possible" == true ]]; then
                for ((j=0; j<m; j++)); do
                    work[$j]=$((work[j] + allocation[i*m+j]))
                done

                finish[$i]=true
                changed=true
            fi
        done
    done

    echo
    echo "========== DETECTION RESULT =========="

    local deadlock=false

    for ((i=0; i<n; i++)); do
        if [[ "${finish[$i]}" == false ]]; then
            echo "DEADLOCK: ${processes[$i]}"
            deadlock=true
        fi
    done

    if [[ "$deadlock" == false ]]; then
        echo "No deadlock detected."
    fi

    echo "======================================"
}
