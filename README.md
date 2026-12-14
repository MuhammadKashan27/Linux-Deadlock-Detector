# Linux Deadlock Detection System

A Linux-based Deadlock Detection System developed using **Bash Shell Scripting**. The project simulates process and resource allocation and detects deadlocks using the Deadlock Detection Algorithm from Operating Systems.

## Overview

Deadlocks occur when processes are unable to proceed because they are waiting for resources held by other processes.

This project provides a way to simulate resource allocation, manage resource requests, monitor system states, and identify deadlocked processes.

The application runs on Ubuntu Linux and uses Bash for its core functionality.

## Features

- **Process Management:** Add processes to the system.
- **Resource Management:** Add resources with multiple instances.
- **Resource Allocation:** Allocate available resource instances to processes.
- **Resource Requests:** Record resource requests made by processes.
- **System State Monitoring:** Display available resources, allocation matrices, and request matrices.
- **Deadlock Detection:** Identify processes involved in a deadlock.
- **Resource Allocation Graph:** Generate a visual representation of resource allocation and requests using Graphviz.
- **Graphical Interface:** GUI development using YAD (Yet Another Dialog).

## Technologies Used

| Technology | Purpose |
|---|---|
| Bash | Core application and logic |
| Ubuntu Linux | Operating environment |
| YAD | Graphical user interface |
| Graphviz | Resource allocation graph |
| Nano | Code editing |
| Git | Version control |

## Project Structure

```text
Deadlock-Detector/
│
├── main.sh
├── gui.sh
├── detector.sh
├── resources.sh
├── README.md
│
├── logs/
│
├── resource_graph.dot
└── resource_graph.png
```

## Deadlock Detection Algorithm

The project implements the standard multiple-instance Deadlock Detection Algorithm.

It uses the following data structures:

- **Available:** Number of available instances of each resource.
- **Allocation:** Resources currently allocated to each process.
- **Request:** Additional resources requested by each process.
- **Work:** A temporary copy of the available resource vector.
- **Finish:** Tracks whether a process can finish execution.

### Algorithm Steps

1. Initialize Work with the Available resource vector.
2. Initialize Finish for all processes.
3. Find an unfinished process whose Request is less than or equal to Work.
4. Assume that process finishes and release its allocated resources back into Work.
5. Mark the process as finished.
6. Repeat until no more processes can finish.
7. Any process remaining unfinished is identified as deadlocked.

## Installation

### 1. Clone the repository

```bash
git clone YOUR_REPOSITORY_URL
```

### 2. Enter the project directory

```bash
cd Deadlock-Detector
```

### 3. Install dependencies

```bash
sudo apt update
sudo apt install yad graphviz git -y
```

### 4. Give execution permissions

```bash
chmod +x main.sh gui.sh detector.sh resources.sh
```

## Running the Application

### Command-Line Interface

```bash
./main.sh
```

### Graphical Interface

```bash
./gui.sh
```

The graphical interface is being developed using YAD to provide a more interactive experience.

## Example Deadlock Scenario

Consider two processes and two resources:

| Process | Allocated Resource | Requested Resource |
|---|---|---|
| P1 | R1 | R2 |
| P2 | R2 | R1 |

Both resources have one instance.

- P1 holds R1 and requests R2.
- P2 holds R2 and requests R1.
- Neither process can proceed.

**Expected detection result:**

```text
========== DETECTION RESULT ==========

DEADLOCK: P1
DEADLOCK: P2

======================================
```

## Learning Objectives

This project demonstrates practical understanding of:

- Operating System resource management.
- Process synchronization concepts.
- Deadlock conditions.
- Resource allocation and requests.
- Deadlock detection algorithms.
- Linux command-line operations.
- Bash scripting and automation.
- Graph-based visualization.


## Authors

-**Muhammad Kashan (Group Leader)**
-**Shaheer Ahmed Khan**
-**Muhammad Musab Anjum**
-**Atta Ur Rehman**
-**Zubair Ahmed**
