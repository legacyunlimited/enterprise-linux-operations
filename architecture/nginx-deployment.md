
# Nginx Web Service Deployment

## Objective

Deploy, validate, and reproduce an Nginx web service
on Ubuntu Linux as the foundation for infrastructure
operations and incident response exercises.

## Environment

- Platform: Killercoda
- Operating system: Ubuntu 24.04 LTS
- Service manager: systemd
- Initial deployment: December 18, 2026
- Environment restoration: December 24, 2026

## Pre-Deployment Assessment

    which nginx
    dpkg -l nginx

The initial assessment confirmed that the Nginx
executable was not found in PATH and no matching
package was registered.

## Installation Procedure

    apt update
    apt install nginx -y
    systemctl start nginx

## Validation Procedure

    nginx -v
    systemctl status nginx --no-pager
    nginx -t
    pgrep -a nginx
    ss -ltnp 'sport = :80'
    curl -I http://localhost

## Verified Results

| Component | Dec 18 | Dec 24 |
|---|---|---|
| Nginx version | 1.24.0 | 1.24.0 |
| Service status | Active | Active |
| Startup configuration | Enabled | Enabled |
| Master PID | 7254 | 35693 |
| Worker PID | 7257 | 35695 |
| IPv4 socket | 0.0.0.0:80 | 0.0.0.0:80 |
| IPv6 socket | [::]:80 | [::]:80 |
| Memory consumption | 1.8M | 1.7M |
| Configuration test | PASS | PASS |
| HTTP response | 200 OK | 200 OK |

## Service Management

Nginx is managed by systemd through:

    /usr/lib/systemd/system/nginx.service

The service successfully completed its pre-start
configuration validation.

## Process Architecture

The Nginx master process manages configuration
and worker processes.

The worker process handles client connections
and HTTP requests.

Process IDs changed between laboratory sessions,
demonstrating that PIDs are dynamically assigned.

## Network Socket Validation

Nginx was listening on TCP port 80 using IPv4
and IPv6 wildcard addresses.

## Application Validation

A local HTTP HEAD request returned HTTP 200 OK,
confirming that the web service was responding.

## Operational Methodology

1. Verify software availability.
2. Verify service status.
3. Validate application configuration.
4. Identify running processes.
5. Verify listening sockets.
6. Confirm application response.

## Environment Restoration

The Nginx environment was successfully restored
and validated on December 24, 2026.

A future Bash deployment script will automate
environment provisioning and validation.

## Conclusion

Nginx deployment and restoration were successful.

The environment is ready for custom website
deployment and controlled incident simulations.

## Limitations

This is a temporary virtual laboratory.

External client connectivity, production load
capacity, security hardening, and high availability
have not been validated.
