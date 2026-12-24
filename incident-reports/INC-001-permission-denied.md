
# INC-001 — Nginx Website Access Denied

## Incident Summary

| Field | Details |
|---|---|
| Incident ID | INC-001 |
| Date | December 24, 2026 |
| Environment | Ubuntu 24.04 LTS / Killercoda |
| Affected service | Nginx |
| Incident category | Filesystem permissions |
| Classification | Unplanned laboratory incident |
| Status | Resolved |
| First observed failure | 09:49:28 UTC |
| Verified recovery | 09:55:34 UTC |
| Observed incident duration | 6 minutes, 6 seconds |

## Description

Following the deployment of a custom HTML website,
Nginx returned HTTP 403 Forbidden when clients
requested the website through localhost.

The Nginx service remained operational, but the
worker process could not access the requested file.

## Impact

The custom infrastructure operations website was
inaccessible through the default URL.

Both HTTP HEAD and GET requests returned HTTP 403.

Impact was limited to the laboratory environment.
No production systems or external users were affected.

## Incident Timeline

| Time (UTC) | Event |
|---|---|
| 09:21:56 | Initial HTTP validation successful |
| 09:32:34 | Automated deployment validation successful |
| 09:36:40 | Default Nginx website returned HTTP 200 |
| 09:49:06 | Custom HTML file modification recorded |
| 09:49:28 | First observed HTTP 403 response |
| 09:51 | Process and log investigation |
| 09:55:34 | HTTP 200 and custom content verified |

## Investigation

### 1. Process Identification

Command:

    ps -ef | grep nginx

Findings:

- Master process PID: 35615
- Master process user: root
- Worker process PID: 35618
- Worker process user: www-data

The worker process responsible for serving HTTP
requests was running under the www-data account.

### 2. Filesystem Permission Inspection

Command:

    ls -l /var/www/html/index.html

Observed result:

    -rw------- 1 root root 1119 Dec 24 09:49 index.html

The website file was owned by root and configured
with permission mode 600.

Only the root owner had read and write permissions.

### 3. Application Error Log Analysis

Command:

    tail -n 10 /var/log/nginx/error.log

Relevant evidence:

    open() "/var/www/html/index.html" failed
    (13: Permission denied)

The operating system denied the Nginx worker
process access to the requested HTML file.

### 4. Access Log Analysis

Command:

    tail -n 10 /var/log/nginx/access.log

Observed failed requests:

    "HEAD / HTTP/1.1" 403 0
    "GET / HTTP/1.1" 403 162

Both requests reached Nginx but were denied access
to the requested resource.

## Root Cause

The custom index.html file was created with
restrictive filesystem permissions of 600.

The Nginx worker process operated as www-data,
while the file was owned by root.

Consequently, the worker process lacked permission
to read the website content.

## Corrective Action

Changed the website file permissions from 600
to 644.

    chmod 644 /var/www/html/index.html

This retained root ownership and write access
while granting read access to other users,
including the Nginx worker process.

No service restart was required.

## Recovery Validation

Commands:

    ls -l /var/www/html/index.html
    systemctl is-active nginx
    curl -I http://localhost
    curl -s http://localhost | grep '<h1>'
    tail -n 5 /var/log/nginx/access.log

Verified results:

| Validation | Result |
|---|---|
| File permissions | 644 |
| Service status | Active |
| HTTP status | 200 OK |
| Website heading | Enterprise Linux Operations |
| Content length | 1119 bytes |
| HEAD request | HTTP 200 |
| GET request | HTTP 200 |

Successful access log entries:

    "HEAD / HTTP/1.1" 200 0
    "GET / HTTP/1.1" 200 1119

## Preventive Actions

- Define website file permissions during deployment.
- Automate website provisioning using Bash.
- Verify HTTP status after deployment.
- Verify expected website content.
- Include permission checks in operational runbooks.

These preventive actions are planned for the next
deployment automation revision.

## Lessons Learned

- A running service does not guarantee that its
  application resources are accessible.
- HTTP 403 can indicate filesystem permission issues.
- Application process identity must be considered
  when investigating access failures.
- Error logs provide evidence for root cause analysis.
- Restarting a service does not correct underlying
  filesystem permission problems.
- Least-privilege permissions should be maintained.

## Preventive Remediation Validation

Date: December 24, 2026

The deployment automation script was updated to
prevent recurrence of the filesystem permission
incident.

The revised script:

- Downloads website content from GitHub.
- Validates the expected HTML content.
- Deploys the website with root ownership.
- Explicitly assigns file permissions of 644.
- Validates the Nginx configuration.
- Verifies service availability.
- Verifies the HTTP response and website content.
- Removes temporary files upon script exit.

## Final Status

The incident was resolved and website functionality
was successfully verified.
