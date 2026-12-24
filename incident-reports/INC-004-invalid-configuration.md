
# INC-004 — Invalid Nginx Configuration

## Incident Summary

| Field | Details |
|---|---|
| Incident ID | INC-004 |
| Date | December 24, 2026 |
| Environment | Ubuntu 24.04 LTS |
| Affected service | Nginx |
| Category | Configuration management |
| Classification | Simulated laboratory incident |
| Status | Resolved |
| Configuration failure detected | 10:47:28 UTC |
| Failed reload | 10:48:24 UTC |
| Successful reload | 10:51:25 UTC |
| Verified recovery | 10:51:52 UTC |
| Failed reload to verified recovery | 3 minutes, 28 seconds |

## Objective

Diagnose an invalid application configuration,
perform a configuration rollback, verify file
integrity and restore a valid configuration
without unnecessarily restarting the service.

## Healthy Baseline

At 10:45:18 UTC:

- Nginx configuration validation succeeded.
- Nginx service was active.
- HTTP requests returned 200 OK.

## Configuration Backup

The original configuration was backed up using:

    cp -a /etc/nginx/nginx.conf /root/nginx.conf.inc004.bak

File integrity was verified using:

    sha256sum /etc/nginx/nginx.conf /root/nginx.conf.inc004.bak

Both files produced the following SHA-256 hash:

    48c6a4ec1e1fd28ccf968490f07e34a1d7f755793b2108a3ed8670b1ee2a0aa2

## Incident Simulation

An unsupported configuration directive was
appended to the Nginx configuration file.

    echo 'invalid_lab_directive on;' >> /etc/nginx/nginx.conf

## Investigation

### Configuration Validation

    nginx -t

Observed error:

    unknown directive "invalid_lab_directive"
    in /etc/nginx/nginx.conf:84

Configuration validation failed.

### Service Availability

    systemctl is-active nginx
    curl -I http://localhost

Results:

- Service remained active.
- HTTP response remained 200 OK.

### Reload Investigation

    systemctl reload nginx

The reload operation failed.

The systemd journal confirmed:

    Control process exited, code=exited,
    status=1/FAILURE

    Reload failed for nginx.service

### Process Investigation

    pgrep -a nginx

Existing processes remained operational:

- Master PID: 28029
- Worker PID: 28030

TCP port 80 remained available through Nginx.

## Root Cause

An unsupported directive was introduced at
line 84 of /etc/nginx/nginx.conf.

The invalid configuration prevented Nginx
from successfully reloading.

The existing processes continued using their
previously loaded valid configuration.

No HTTP outage was observed during the
recorded availability checks.

## Corrective Action

Restored the last known-good configuration.

    cp -a /root/nginx.conf.inc004.bak /etc/nginx/nginx.conf

Verified matching SHA-256 hashes.

    sha256sum /etc/nginx/nginx.conf /root/nginx.conf.inc004.bak

Validated and reloaded the configuration.

    nginx -t && systemctl reload nginx

The systemd journal confirmed a successful
reload at 10:51:25 UTC.

## Recovery Validation

| Validation | Result |
|---|---|
| Configuration integrity | Verified |
| Configuration syntax | Valid |
| Reload operation | Successful |
| Service state | Active |
| Master PID | 28029 |
| New worker PID | 48380 |
| IPv4 TCP port 80 | Listening |
| IPv6 TCP port 80 | Listening |
| HTTP response | 200 OK |
| Website heading | Verified |

Recovery was verified at 10:51:52 UTC.

## Preventive Improvements

- Back up configuration before making changes.
- Verify backup integrity using SHA-256.
- Validate configuration before applying changes.
- Use conditional command execution.
- Prefer reload over restart when appropriate.
- Maintain version-controlled configurations.
- Verify application functionality after changes.

## Lessons Learned

- Configuration on disk can differ from the
  configuration currently loaded in memory.
- A failed reload does not necessarily stop
  an existing application.
- A successful Nginx reload can replace worker
  processes while retaining the master process.
- Configuration rollback restores a known-good
  application state.
- Service status alone does not establish
  configuration validity.

## Final Status

The invalid configuration was successfully
removed and the original configuration restored.

Nginx remained operational during the recorded
availability checks.

No production systems were affected.
