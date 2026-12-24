
# Infrastructure Connectivity and Storage Validation

## Objective

Validate network connectivity, DNS resolution, HTTPS
communication, and filesystem configuration before
deploying the Nginx web service.

## Environment

- Platform: Killercoda
- Operating system: Ubuntu 24.04 LTS
- Test date: December 18, 2026
- Primary interface: enp1s0
- Server IP: 172.30.1.2/24
- Local subnet: 172.30.1.0/24
- Default gateway: 172.30.1.1

## Validation Results

| Test | Command | Result |
|---|---|---|
| Filesystem identification | lsblk -f | PASS |
| Network link | ip link show enp1s0 | PASS |
| Gateway reachability | ping -c 4 172.30.1.1 | PASS |
| External reachability | ping -c 4 8.8.8.8 | PASS |
| DNS resolution | dig google.com | PASS |
| HTTPS connectivity | curl -I https://google.com | PASS |

## Storage Assessment

| Device | Filesystem | Mount Point | Utilization |
|---|---|---|---|
| /dev/vda1 | ext4 | / | 30% |
| /dev/vda15 | FAT32 | /boot/efi | 6% |
| /dev/vda16 | ext4 | /boot | 13% |

Root filesystem available capacity: 12.9 GiB.

## Network Assessment

The primary network interface reported UP and LOWER_UP,
confirming administrative enablement and operational
link connectivity.

### Gateway Connectivity

- Destination: 172.30.1.1
- Packets transmitted: 4
- Packets received: 4
- Packet loss: 0%
- Average RTT: 0.105 ms

### External Connectivity

- Destination: 8.8.8.8
- Packets transmitted: 4
- Packets received: 4
- Packet loss: 0%
- Average RTT: 11.377 ms

## DNS Validation

- Domain: google.com
- DNS resolver: 8.8.8.8
- Transport protocol: UDP
- Destination port: 53
- Status: NOERROR
- Returned IPv4 address: 142.251.211.174
- Query time: 14 ms

## HTTPS Validation

- Requested URL: https://google.com
- HTTP response: HTTP/2 301
- Redirect: https://www.google.com/

The HTTP response confirmed successful communication
with the external HTTPS service.

## Troubleshooting Methodology

1. Verify the underlying network link.
2. Confirm IP address configuration.
3. Inspect the routing table.
4. Test gateway reachability.
5. Test external IP reachability.
6. Verify DNS resolution.
7. Verify application-level connectivity.

## Conclusion

All initial validation checks passed. The environment
was ready for the initial Nginx deployment.

## Limitations

Results represent a point-in-time assessment of a
temporary virtual laboratory. Successful tests do not
guarantee connectivity to every external destination.
