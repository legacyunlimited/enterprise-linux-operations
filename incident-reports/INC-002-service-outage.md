
# INC-002 — Nginx Service Outage

## Incident Summary

| Field | Details |
|---|---|
| Incident ID | INC-002 |
| Date | December 24, 2026 |
| Environment | Ubuntu 24.04 LTS / Killercoda |
| Affected service | Nginx |
| Category | Service availability |
| Classification | Simulated laboratory incident |
| Severity | Critical (simulated) |
| Status | Resolved |
| Service stopped | 10:13:41 UTC |
| Verified recovery | 10:14:46 UTC |
| Time to verified recovery | 1 minute, 5 seconds |

## Objective

Practice layered infrastructure troubleshooting
by diagnosing and recovering from a complete
web service outage.

## Healthy Baseline

Before simulating the incident, the following
conditions were verified:

- Nginx service was active.
- Master process PID: 35615.
- Worker process PID: 35618.
- TCP port 80 was listening on IPv4 and IPv6.
- HTTP requests returned 200 OK.
- Website content length was 1118 bytes.

Baseline recorded at 10:13:06 UTC.

## Incident Simulation

The Nginx service was intentionally stopped
within the isolated laboratory environment.

    systemctl stop nginx

## Impact

The infrastructure operations website became
unavailable.

HTTP clients could not establish a connection
to TCP port 80.

No production systems were affected.

## Incident Timeline

| Time (UTC) | Event |
|---|---|
| 10:13:06 | Healthy baseline verified |
| 10:13:41 | Nginx service stopped |
| 10:13:57 | Connection failure and inactive service confirmed |
| 10:14:46 | Service recovery and website functionality verified |

## Investigation

### 1. Application Connectivity

Command:

    curl -I --max-time 5 http://localhost

Observed result:

    curl: (7) Failed to connect to localhost
    port 80 after 0 ms:
    Couldn't connect to server

The client could not establish a connection
to the web server.

### 2. Service Status

Command:

    systemctl status nginx --no-pager

Observed result:

    Active: inactive (dead)

The service was installed and enabled but
was not currently running.

The previous main process exited successfully.

    Main PID: 35615
    (code=exited, status=0/SUCCESS)

### 3. Process Investigation

Command:

    pgrep -a nginx

No matching processes were returned.

### 4. Network Socket Investigation

Command:

    ss -ltnp 'sport = :80'

No listening TCP sockets were present on port 80.

### 5. Systemd Journal Analysis

Command:

    journalctl -u nginx -n 20 --no-pager

Relevant journal entries:

    Stopping nginx.service...
    nginx.service: Deactivated successfully.
    Stopped nginx.service...

The journal confirmed an orderly service shutdown
rather than an unexpected application crash.

## Root Cause

The Nginx service was deliberately stopped as
part of the controlled incident simulation.

The shutdown terminated the master and worker
processes and closed the listening TCP sockets.

Consequently, HTTP clients could not establish
a connection to the application.

## Corrective Action

The service was restored using:

    systemctl start nginx

No configuration changes or software
reinstallation were required.

## Recovery Validation

Commands:

    date -u
    systemctl is-active nginx
    pgrep -a nginx
    ss -ltnp 'sport = :80'
    curl -I http://localhost
    curl -s http://localhost | grep '<h1>'

Verified results:

| Validation | Result |
|---|---|
| Service status | Active |
| New master PID | 112474 |
| New worker PID | 112475 |
| IPv4 TCP port 80 | Listening |
| IPv6 TCP port 80 | Listening |
| HTTP response | 200 OK |
| Content length | 1118 bytes |
| Website heading | Enterprise Linux Operations |

Recovery was verified at 10:14:46 UTC.

## Preventive and Operational Improvements

Planned improvements:

- Implement automated service health checks.
- Monitor TCP port availability.
- Monitor HTTP response codes.
- Document a service outage recovery runbook.
- Implement scheduled health checks and logging.

## Lessons Learned

- An enabled service is not necessarily running.
- Connection failures differ from HTTP errors.
- Process and socket inspection help isolate
  service availability problems.
- Systemd journal entries help distinguish
  orderly shutdowns from application failures.
- Starting a service creates new process IDs.
- Recovery must be validated at both the service
  and application levels.

## Final Status

The simulated incident was successfully resolved.
Nginx and the custom website were fully operational
at the time of recovery verification.
