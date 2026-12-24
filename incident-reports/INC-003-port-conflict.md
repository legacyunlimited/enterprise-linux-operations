
# INC-003 — TCP Port Conflict

## Incident Summary

| Field | Details |
|---|---|
| Incident ID | INC-003 |
| Date | December 24, 2026 |
| Environment | Ubuntu 24.04 LTS |
| Affected service | Nginx |
| Category | Network socket conflict |
| Classification | Simulated laboratory incident |
| Status | Resolved |
| Initial service shutdown | 10:33:48 UTC |
| Startup failure | 10:36:01 UTC |
| Verified recovery | 10:40:32 UTC |
| Failed startup to verified recovery | 4 minutes, 31 seconds |

## Objective

Diagnose and resolve a service startup failure
caused by a competing application occupying
a required TCP port.

## Incident Simulation

Nginx was intentionally stopped.

A temporary Python HTTP server was started
on 127.0.0.1:80 using a dedicated laboratory
directory.

The Python process occupied TCP port 80.

An attempt to start Nginx subsequently failed.

## Symptoms

- Nginx entered a failed service state.
- Nginx configuration validation succeeded.
- TCP port 80 was occupied by Python.
- The expected Nginx website was unavailable.
- The temporary Python website responded to
  IPv4 HTTP requests.

## Investigation

### Service Status

    systemctl status nginx --no-pager

Result:

    Active: failed (Result: exit-code)

### Systemd Journal

    journalctl -u nginx -n 20 --no-pager

Observed error:

    bind() to 0.0.0.0:80 failed
    (98: Address already in use)

### Configuration Validation

    nginx -t

Result: Configuration test successful.

### Socket Investigation

    ss -ltnp 'sport = :80'

Identified listening endpoint:

    127.0.0.1:80

Responsible process:

    python3, PID 17742, FD 3

### Process Identification

    ps -fp 17742

Confirmed that the process was the temporary
Python HTTP server created for the simulation.

## Root Cause

The Python HTTP server occupied 127.0.0.1:80.

Nginx attempted to bind to 0.0.0.0:80,
which includes all local IPv4 addresses.

The operating system rejected the overlapping
binding request with EADDRINUSE (error 98).

The failure was caused by runtime resource
contention rather than invalid configuration.

## Corrective Action

Confirmed the identity of the competing process.

    ps -fp 17742

Terminated the temporary Python server.

    kill 17742

Verified that TCP port 80 was available.

    ss -ltnp 'sport = :80'

Validated configuration and restored Nginx.

    nginx -t
    systemctl start nginx

## Recovery Validation

    systemctl is-active nginx
    pgrep -a nginx
    ss -ltnp 'sport = :80'
    curl -I http://localhost
    curl -s http://localhost | grep '<h1>'

| Validation | Result |
|---|---|
| Service state | Active |
| Master PID | 28029 |
| Worker PID | 28030 |
| IPv4 port 80 | Listening |
| IPv6 port 80 | Listening |
| HTTP status | 200 OK |
| Website size | 1118 bytes |
| Expected website heading | Verified |

Recovery verified at 10:40:32 UTC.

## Preventive Improvements

- Check port availability during deployment.
- Monitor application-specific HTTP responses.
- Document expected listening ports.
- Identify competing processes before termination.
- Maintain a port conflict troubleshooting runbook.

## Lessons Learned

- Valid configuration does not guarantee
  successful application startup.
- A listening port does not guarantee that
  the intended application is running.
- Wildcard IPv4 bindings can conflict with
  specific local IPv4 bindings.
- The ss command identifies listening sockets
  and their associated processes.
- SIGTERM requests process termination.
- Recovery must include application-level
  validation.

## Final Status

The simulated port conflict was successfully
resolved without reinstalling Nginx, changing
its configuration or rebooting the server.

No production systems were affected.
