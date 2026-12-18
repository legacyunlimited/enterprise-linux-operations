
# Linux Infrastructure Environment

## Overview

This document establishes the initial system baseline for the Enterprise Linux Infrastructure Operations and Incident Response project.

The objective is to assess system resources, storage, network configuration, administrative privileges, and service management capabilities before deploying applications.

## Environment Specifications

| Component | Configuration |
|---|---|
| Lab platform | Killercoda |
| Operating system | Ubuntu 24.04.5 LTS |
| Hostname | ubuntu |
| Kernel version | 6.8.0-155-generic |
| Logical CPUs available | 1 |
| Total RAM | 1.9 GiB |
| Available RAM | 1.4 GiB |
| Swap capacity | 1.0 GiB |
| Swap usage | 0 bytes |
| Virtual disk | /dev/vda - 20 GiB |
| Main filesystem capacity | 19 GiB |
| Filesystem utilization | 30% |
| Available storage | 13 GiB |
| Primary network interface | enp1s0 |
| IP address | 172.30.1.2/24 |
| Default gateway | 172.30.1.1 |
| Service manager | systemd |
| Current user | root |

## Network Interfaces

| Interface | IP Address | State | Purpose |
|---|---|---|---|
| lo | 127.0.0.1/8 | UNKNOWN | Internal communication |
| enp1s0 | 172.30.1.2/24 | UP | Primary network connection |
| docker0 | 172.17.0.1/16 | DOWN | Docker virtual bridge |

## Storage Configuration

| Device | Type | Size | Mount Point |
|---|---|---|---|
| vda | Virtual disk | 20 GiB | N/A |
| vda1 | Partition | 19 GiB | / |
| vda14 | Partition | 4 MiB | Not mounted |
| vda15 | Partition | 106 MiB | /boot/efi |
| vda16 | Partition | 913 MiB | /boot |

## Baseline Assessment Commands

| Command | Operational Purpose |
|---|---|
| `cat /etc/os-release` | Identify the operating system |
| `hostname` | Identify the computer |
| `whoami` | Identify the current user |
| `id` | Identify user and group memberships |
| `pwd` | Identify the current working directory |
| `uname -r` | Identify the running kernel version |
| `nproc` | Determine available logical CPUs |
| `free -h` | Assess memory and swap availability |
| `df -h` | Assess filesystem capacity |
| `lsblk` | Identify disks and partitions |
| `ip addr` | Inspect network interfaces and IP addresses |
| `ip route` | Inspect routing and gateway configuration |
| `ps -p 1 -o comm=` | Identify the initial system process |

## Initial Assessment

- Sufficient available memory for initial application deployment.
- Main filesystem is only 30% utilized.
- No swap usage observed.
- Primary network interface is operational.
- Default gateway is configured.
- Systemd is running as PID 1.
- External network connectivity and DNS resolution have not yet been verified.
- Filesystem types require additional verification.

## Environment Limitations

This is a temporary, virtualized Linux laboratory. System specifications and network addresses may change between sessions.

All infrastructure incidents are controlled laboratory simulations rather than commercial production incidents.

## Next Milestone

- Verify filesystem types.
- Verify network connectivity.
- Verify DNS resolution.
- Install and configure Nginx.
- Establish a web service availability baseline.
