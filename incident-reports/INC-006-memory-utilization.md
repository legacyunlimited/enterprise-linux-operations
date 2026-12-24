
# INC-006 — Memory Utilization

## Incident Summary

| Field | Details |
|---|---|
| Incident ID | INC-006 |
| Date | December 24, 2026 |
| Environment | Ubuntu 24.04 LTS |
| Category | System performance |
| Classification | Simulated laboratory incident |
| Status | Resolved |
| Baseline recorded | 11:11:02 UTC |
| Investigation | 11:12:14 UTC |
| Recovery verified | 11:15:45 UTC |
| Total RAM | 1903 MiB |

## Objective

Investigate a controlled memory-intensive
workload, identify the responsible process,
evaluate swap activity and verify memory
recovery after process termination.

## Healthy Baseline

Commands used:

    free -h
    free -m
    swapon --show
    vmstat 1 5
    ps -eo pid,ppid,comm,%mem,rss --sort=-rss

Baseline measurements:

- Total memory: 1903 MiB
- Used memory: 473 MiB
- Free memory: 579 MiB
- Available memory: 1429 MiB
- Swap used: 0 MiB

## Incident Simulation

A temporary Python workload was created:

    timeout 120s python3 -c 'import time; data = bytearray(512 * 1024 * 1024); time.sleep(120)' &

The workload requested 512 MiB of memory
and was limited to approximately 120 seconds.

## Investigation

Commands used:

    free -m
    vmstat 1 5
    ps -eo pid,ppid,comm,%mem,rss,vsz --sort=-rss

Observed process information:

| Metric | Result |
|---|---|
| Parent PID | 84274 |
| Child PID | 84275 |
| Process | python3 |
| Memory utilization | 27.4% |
| RSS | 534492 KiB |
| VSZ | 542640 KiB |

Available memory decreased from 1429 MiB
to 913 MiB.

Used memory increased by 516 MiB.

## Root Cause

The temporary Python process allocated
512 MiB of memory.

Additional memory consumption was consistent
with Python runtime overhead and normal
system activity.

## Application Impact

Nginx remained active.

- HTTP status: 200
- Observed response time: 0.001931 seconds
- Swap activity: 0

The server retained substantial available
memory throughout the recorded checks.

No memory exhaustion, OOM event or
application outage was observed.

## Resolution

The workload automatically terminated after
reaching its configured timeout.

The shell reported:

    Exit 124

Exit code 124 confirmed that the timeout
limit was reached.

Both the parent and child processes were
no longer present.

## Recovery Validation

| Metric | Before | During | After |
|---|---|---|---|
| Used RAM (MiB) | 473 | 989 | 473 |
| Free RAM (MiB) | 579 | 78 | 593 |
| Available RAM (MiB) | 1429 | 913 | 1429 |
| Swap used (MiB) | 0 | 0 | 0 |

Additional validation:

- CPU idle: 91–95% during vmstat intervals
- Swap-in activity: 0
- Swap-out activity: 0
- Temporary Python process: terminated
- Nginx service: active
- HTTP response: 200 OK

## Preventive Improvements

- Monitor available memory.
- Investigate resident memory consumption.
- Monitor sustained swap activity.
- Establish memory utilization baselines.
- Investigate unexpected memory growth.
- Use bounded workloads for laboratory testing.

## Lessons Learned

- Free memory and available memory differ.
- Linux uses RAM for filesystem caching.
- RSS represents resident memory.
- VSZ represents virtual address space.
- Configured swap does not imply active swapping.
- Linux releases private process memory
  when a process terminates.
- Low free memory alone does not establish
  a memory pressure incident.

## Final Status

The controlled memory workload terminated
successfully through its configured timeout.

Available memory returned to baseline.

Nginx remained operational during all
recorded application checks.

No production systems were affected.
