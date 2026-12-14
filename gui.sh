
#!/bin/bash

source ./resources.sh
source ./detector.sh

PROJECT="$HOME/Deadlock-Detector"

# ==============================
# THEME
# ==============================

export GTK_THEME="Adwaita:dark"

# ==============================
# HELPER FUNCTIONS
# ==============================

notify() {
    yad --info --title="Deadlock Detector" \
        --width=350 --text="$1"
}

error() {
    yad --error --title="System Error" --text="$1"
}

# ==============================
# DASHBOARD
# ==============================

dashboard() {
    while true; do

        choice=$(yad --list \
            --title="LINUX DEADLOCK DETECTOR" \
            --width=900 --height=600 \
            --center \
            --separator="" \
            --column="ID" --column="SYSTEM MODULE" \
            --hide-column=1 \
            --print-column=1 \
            --button="Exit:1" \
            --button="Open Module:0" \
            "1" "Dashboard Overview" \
            "2" "Process Management" \
            "3" "Resource Management" \
            "4" "Resource Allocation" \
            "5" "Resource Requests" \
            "6" "System State" \
            "7" "Deadlock Detection" \
            "8" "Resource Allocation Graph")

        status=$?
        [[ $status -ne 0 ]] && break

        case "$choice" in
            1) overview ;;
            2) add_process_gui ;;
            3) add_resource_gui ;;
            4) allocate_gui ;;
            5) request_gui ;;
            6) show_state_gui ;;
            7) detect_gui ;;
            8) graph_gui ;;
        esac
    done
}

# ==============================
# OVERVIEW
# ==============================

overview() {
    yad --info \
        --title="Dashboard Overview" \
        --width=500 \
        --text="LINUX DEADLOCK DETECTOR

SYSTEM OVERVIEW

Processes: ${#processes[@]}
Resources: ${#resources[@]}

Available Resources: ${available[*]}

SYSTEM STATUS: ONLINE"
}

# ==============================
# ADD PROCESS
# ==============================

add_process_gui() {
    name=$(yad --entry --title="Add Process" \
        --text="Enter process name:")

    [[ $? -ne 0 || -z "$name" ]] && return

    for p in "${processes[@]}"; do
        [[ "$p" == "$name" ]] && {
            error "Process already exists!"
            return
        }
    done

    processes+=("$name")

    for ((j=0; j<${#resources[@]}; j++)); do
        allocation+=(0)
        request+=(0)
    done

    notify "Process $name added successfully!"
}

# ==============================
# ADD RESOURCE
# ==============================

add_resource_gui() {
    name=$(yad --entry --title="Add Resource" \
        --text="Enter resource name:")

    [[ $? -ne 0 || -z "$name" ]] && return

    for r in "${resources[@]}"; do
        [[ "$r" == "$name" ]] && {
            error "Resource already exists!"
            return
        }
    done

    count=$(yad --entry --title="Resource Instances" \
        --text="Enter number of instances:")

    [[ $? -ne 0 ]] && return

    if [[ ! "$count" =~ ^[0-9]+$ ]] || ((count < 1)); then
        error "Enter a valid positive number!"
        return
    fi

    old_m=${#resources[@]}
    n=${#processes[@]}

    new_allocation=()
    new_request=()

    for ((i=0; i<n; i++)); do
        for ((j=0; j<old_m; j++)); do
            idx=$((i*old_m+j))
            new_allocation+=("${allocation[$idx]:-0}")
            new_request+=("${request[$idx]:-0}")
        done
        new_allocation+=(0)
        new_request+=(0)
    done

    allocation=("${new_allocation[@]}")
    request=("${new_request[@]}")

    resources+=("$name")
    available+=("$count")

    notify "Resource $name added successfully!"
}

# ==============================
# SELECT ITEMS
# ==============================

select_process() {
    yad --list --title="Select Process" \
        --column="Processes" "${processes[@]}" \
        --height=300 --width=350 \
        --print-column=1
}

select_resource() {
    yad --list --title="Select Resource" \
        --column="Resources" "${resources[@]}" \
        --height=300 --width=350 \
        --print-column=1
}

# ==============================
# ALLOCATE RESOURCE
# ==============================

allocate_gui() {
    ((${#processes[@]} == 0 || ${#resources[@]} == 0)) && {
        error "Add processes and resources first!"
        return
    }

    p=$(select_process) || return
    [[ -z "$p" ]] && return

    r=$(select_resource) || return
    [[ -z "$r" ]] && return

    amount=$(yad --entry --title="Allocate Resource" \
        --text="Enter allocation amount:")

    [[ $? -ne 0 ]] && return

    if [[ ! "$amount" =~ ^[0-9]+$ ]] || ((amount < 1)); then
        error "Invalid amount!"
        return
    fi

    pi=-1
    ri=-1

    for i in "${!processes[@]}"; do
        [[ "${processes[$i]}" == "$p" ]] && pi=$i
    done

    for i in "${!resources[@]}"; do
        [[ "${resources[$i]}" == "$r" ]] && ri=$i
    done

    m=${#resources[@]}
    idx=$((pi*m+ri))

    if ((amount > available[ri])); then
        error "Not enough available instances!"
        return
    fi

    available[ri]=$((available[ri]-amount))
    allocation[idx]=$(( ${allocation[$idx]:-0} + amount ))

    notify "Resource allocated successfully!"
}

# ==============================
# REQUEST RESOURCE
# ==============================

request_gui() {
    ((${#processes[@]} == 0 || ${#resources[@]} == 0)) && {
        error "Add processes and resources first!"
        return
    }

    p=$(select_process) || return
    [[ -z "$p" ]] && return

    r=$(select_resource) || return
    [[ -z "$r" ]] && return

    amount=$(yad --entry --title="Request Resource" \
        --text="Enter requested amount:")

    [[ $? -ne 0 ]] && return

    if [[ ! "$amount" =~ ^[0-9]+$ ]] || ((amount < 1)); then
        error "Invalid amount!"
        return
    fi

    pi=-1
    ri=-1

    for i in "${!processes[@]}"; do
        [[ "${processes[$i]}" == "$p" ]] && pi=$i
    done

    for i in "${!resources[@]}"; do
        [[ "${resources[$i]}" == "$r" ]] && ri=$i
    done

    idx=$((pi*${#resources[@]}+ri))
    request[idx]=$(( ${request[$idx]:-0} + amount ))

    notify "Resource request recorded!"
}

# ==============================
# SYSTEM STATE
# ==============================

show_state_gui() {
    output="SYSTEM STATE\n\n"
    output+="PROCESSES: ${processes[*]}\n"
    output+="RESOURCES: ${resources[*]}\n\n"
    output+="AVAILABLE: ${available[*]}\n\n"
    output+="ALLOCATION MATRIX\n"

    m=${#resources[@]}

    for ((i=0; i<${#processes[@]}; i++)); do
        output+="${processes[$i]}: "
        for ((j=0; j<m; j++)); do
            idx=$((i*m+j))
            output+="${allocation[$idx]:-0} "
        done
        output+="\n"
    done

    output+="\nREQUEST MATRIX\n"

    for ((i=0; i<${#processes[@]}; i++)); do
        output+="${processes[$i]}: "
        for ((j=0; j<m; j++)); do
            idx=$((i*m+j))
            output+="${request[$idx]:-0} "
        done
        output+="\n"
    done

    yad --text-info --title="System State" \
        --width=650 --height=500 \
        --filename=<(printf "%b" "$output")
}

# ==============================
# DETECT DEADLOCK
# ==============================

detect_gui() {
    n=${#processes[@]}
    m=${#resources[@]}

    ((n == 0 || m == 0)) && {
        error "Add processes and resources first!"
        return
    }

    work=("${available[@]}")
    finish=()

    for ((i=0; i<n; i++)); do
        finish[$i]=false
    done

    changed=true

    while [[ "$changed" == true ]]; do
        changed=false

        for ((i=0; i<n; i++)); do
            [[ "${finish[$i]}" == true ]] && continue

            possible=true

            for ((j=0; j<m; j++)); do
                idx=$((i*m+j))

                if (( ${request[$idx]:-0} > work[j] )); then
                    possible=false
                    break
                fi
            done

            if [[ "$possible" == true ]]; then
                for ((j=0; j<m; j++)); do
                    idx=$((i*m+j))
                    work[$j]=$((work[j]+${allocation[$idx]:-0}))
                done

                finish[$i]=true
                changed=true
            fi
        done
    done

    result="DEADLOCK DETECTION RESULTS\n\n"
    deadlock=false

    for ((i=0; i<n; i++)); do
        if [[ "${finish[$i]}" == false ]]; then
            result+="DEADLOCK: ${processes[$i]}\n"
            deadlock=true
        fi
    done

    [[ "$deadlock" == false ]] && result+="No deadlock detected!"

    yad --info --title="Detection Results" \
        --width=450 --text="$result"
}

# ==============================
# RESOURCE ALLOCATION GRAPH
# ==============================

graph_gui() {
    command -v dot >/dev/null 2>&1 || {
        error "Install Graphviz first!"
        return
    }

    ((${#processes[@]} == 0 || ${#resources[@]} == 0)) && {
        error "Add processes and resources first!"
        return
    }

    graph="$PROJECT/resource_graph.dot"
    image="$PROJECT/resource_graph.png"

    {
        echo 'digraph ResourceGraph {'
        echo 'rankdir=LR;'
        echo 'graph [bgcolor="#1e1e2e", pad="0.4"];'
        echo 'node [fontname="Arial", style=filled, fontcolor="black"];'

        for i in "${!processes[@]}"; do
            printf 'P%d [label="%s", shape=ellipse, fillcolor="#89b4fa"];\n' \
                "$i" "${processes[$i]}"
        done

        for j in "${!resources[@]}"; do
            printf 'R%d [label="%s\nAvailable: %s", shape=box, fillcolor="#f9e2af"];\n' \
                "$j" "${resources[$j]}" "${available[$j]}"
        done

        m=${#resources[@]}

        for ((i=0; i<${#processes[@]}; i++)); do
            for ((j=0; j<m; j++)); do
                idx=$((i*m+j))

                if (( ${allocation[$idx]:-0} > 0 )); then
                    printf 'R%d -> P%d [label="Allocated: %s", color="#a6e3a1", fontcolor="white"];\n' \
                        "$j" "$i" "${allocation[$idx]}"
                fi

                if (( ${request[$idx]:-0} > 0 )); then
                    printf 'P%d -> R%d [label="Requested: %s", color="#f38ba8", fontcolor="white"];\n' \
                        "$i" "$j" "${request[$idx]}"
                fi
            done
        done

        echo '}'
    } > "$graph"

    if dot -Tpng "$graph" -o "$image"; then
        xdg-open "$image" >/dev/null 2>&1 &
        notify "Resource Allocation Graph generated!"
    else
        error "Graph generation failed!"
    fi
}

# ==============================
# START APPLICATION
# ==============================

dashboard

