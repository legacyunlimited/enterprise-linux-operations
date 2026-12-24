
# INC-005 — High CPU Utilization

## Incident Summary

| Field | Details |
|---|---|
| Incident ID | INC-005 |
| Date | December 24, 2026 |
| Environment | Ubuntu 24.04 LTS |
| Category | System performance |
| Classification | Simulated laboratory incident |
| Status | Resolved |
| Healthy baseline | 10:58:15 UTC |
| Investigation | 10:59:43 UTC |
| Recovery verified | 11:02:14 UTC |
| Available logical processors | 1 |

## Objective

Simulate a CPU-intensive workload, identify
the responsible process, evaluate application
availability and verify system recovery.

## Healthy Baseline

- Logical processors: 1
- One-minute load average: 0.08
- Five-minute load average: 0.06
- Fifteen-minute load average: 0.15
- Available memory: 1427.4 MiB
- Swap utilization: 0 MiB

## Incident Simulation

A bounded CPU-intensive workload was started:

    timeout 120s yes > /dev/null &

The timeout limited the workload duration
to approximately two minutes.

## Investigation

Commands used:

    nproc
    uptime
    top
    ps -eo pid,ppid,comm,%cpu,%mem --sort=-%cpu

Observed process information:

| Process | PID | PPID | CPU |
|---|---|---|---|
| timeout | 62084 | 12931 | 0.0% in top snapshot |
| yes | 62085 | 62084 | 93.1% in ps |

Load averages increased to:

- 1 minute: 0.82
- 5 minutes: 0.25
- 15 minutes: 0.21

## Root Cause

The yes process continuously generated output
that was redirected to /dev/null.

This created a CPU-intensive workload on a
server with one available logical processor.

## Application Impact

Nginx remained active during the simulation.

- HTTP status: 200
- Observed response time: 0.001676 seconds

No application outage was observed.

A pre-incident HTTP response-time baseline
was not collected.

## Resolution

The workload was bounded by a 120-second
timeout.

A subsequent termination attempt returned:

    bash: kill: (62084) - No such process

The timeout process was no longer present.

The CPU-intensive workload was no longer
observed among the highest CPU consumers.

These observations were consistent with
automatic workload termination.

## Recovery Validation

Commands used:

    uptime
    top
    vmstat 1 5
    systemctl is-active nginx

| Metric | Recovery result |
|---|---|
| One-minute load average | 0.42 |
| CPU idle snapshot | 100% |
| Interval-based CPU idle | 89–94% |
| Swap activity | 0 |
| CPU I/O wait | 0% |
| Nginx service | Active |
| HTTP response | 200 OK |
| Observed response time | 0.000726 seconds |

## Evidence Limitations

The initial top output was truncated using
tail, removing the CPU summary and the
highest-consuming processes.

Process-level CPU consumption was confirmed
using ps, but system-wide CPU utilization
during the incident was not captured.

The HTTP response-time measurements were
individual observations, not a benchmark.

## Preventive Improvements

- Monitor sustained CPU utilization.
- Compare load average with processor count.
- Investigate resource-intensive processes.
- Use bounded workloads for laboratory testing.
- Establish application performance baselines.
- Verify system and application recovery.

## Lessons Learned

- CPU utilization and load average differ.
- Load average decreases gradually after recovery.
- ps reports lifetime-average process CPU usage.
- top reports recent CPU activity.
- vmstat provides system-wide resource statistics.
- Parent processes can manage child processes.
- High CPU utilization does not necessarily
  cause an application outage.

## Final Status

The simulated CPU-intensive workload ended
and healthy CPU activity was verified.

Nginx remained operational during the
recorded application checks.

No production systems were affected.
