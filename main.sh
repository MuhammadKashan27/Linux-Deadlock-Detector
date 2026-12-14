
#!/bin/bash

# Load project modules
source ./resources.sh
source ./detector.sh

while true; do
    clear

    echo "======================================"
    echo "       LINUX DEADLOCK DETECTOR"
    echo "======================================"
    echo "1. Add Process"
    echo "2. Add Resource"
    echo "3. Allocate Resource"
    echo "4. Request Resource"
    echo "5. Display System State"
    echo "6. Detect Deadlock"
    echo "7. Exit"
    echo "======================================"

    read -rp "Enter your choice: " choice

    case "$choice" in
        1)
            add_process
            ;;
        2)
            add_resource
            ;;
        3)
            allocate_resource
            ;;
        4)
            request_resource
            ;;
        5)
            show_system_state
            ;;
        6)
            detect_deadlock
            ;;
        7)
            echo "Exiting Deadlock Detector..."
            exit 0
            ;;
        *)
            echo "Invalid choice!"
            ;;
    esac

    echo
    read -rp "Press Enter to continue..."
done
