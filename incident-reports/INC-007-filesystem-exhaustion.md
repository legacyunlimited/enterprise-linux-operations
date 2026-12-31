
# INC-007 — Filesystem Space Exhaustion

## Incident Summary

| Field | Details |
|---|---|
| Incident ID | INC-007 |
| Date | December 24, 2026 |
| Environment | Ubuntu 24.04 LTS |
| Category | Filesystem capacity |
| Classification | Simulated laboratory incident |
| Status | Resolved; cleanup pending |
| Investigation | 11:23:11 UTC |
| Affected filesystem | tmpfs |
| Mount point | /mnt/disk-lab |
| Filesystem capacity | 64 MiB |

## Objective

Simulate filesystem capacity exhaustion,
identify the responsible files, distinguish
capacity exhaustion from inode exhaustion,
and restore successful write operations.

## Laboratory Isolation

A temporary 64 MiB tmpfs filesystem was
created to avoid filling the root filesystem.

    mkdir -p /mnt/disk-lab
    mount -t tmpfs -o size=64M tmpfs /mnt/disk-lab

## Incident Simulation

Two temporary files were created:

    dd if=/dev/zero of=/mnt/disk-lab/application.log bs=1M count=50

    dd if=/dev/zero of=/mnt/disk-lab/overflow.log bs=1M count=20

The second command failed with:

    No space left on device

Only 14 MiB of the requested 20 MiB
was successfully written.

## Investigation

Commands used:

    df -h /mnt/disk-lab
    df -i /mnt/disk-lab
    du -ah /mnt/disk-lab | sort -hr
    ls -lh /mnt/disk-lab
    ls -li /mnt/disk-lab
    findmnt /mnt/disk-lab

Observed filesystem measurements:

| Metric | Result |
|---|---|
| Capacity | 64 MiB |
| Used | 64 MiB |
| Available | 0 MiB |
| Utilization | 100% |
| Total inodes | 243611 |
| Used inodes | 3 |
| Available inodes | 243608 |

Identified storage consumers:

- application.log: 50 MiB
- overflow.log: 14 MiB

## Root Cause

The temporary files consumed all available
filesystem data capacity.

Inode exhaustion was ruled out because
243608 inodes remained available.

## Impact

An additional write operation failed:

    echo "Application health check" > /mnt/disk-lab/health.log

The shell reported:

    No space left on device

The health.log file was created but contained
zero bytes.

## Scope Validation

The root filesystem remained operational.

- Root filesystem: /dev/vda1
- Root filesystem capacity: 19 GiB
- Available root capacity: approximately 13 GiB
- Root utilization: 30%
- Nginx service: active
- HTTP response: 200 OK
- Swap utilization: 0 MiB

## Resolution

The disposable application.log file
was removed:

    rm /mnt/disk-lab/application.log

Filesystem utilization decreased from
100% to 22%.

Approximately 50 MiB of capacity
was recovered.

## Recovery Validation

The previously failed write was retried:

    echo "Application health check" > /mnt/disk-lab/health.log

The file contents were verified:

    cat /mnt/disk-lab/health.log

Successful output:

    Application health check

| Metric | Before | After |
|---|---|---|
| Used space | 64 MiB | 14 MiB |
| Available space | 0 MiB | 50 MiB |
| Utilization | 100% | 22% |
| Write operation | Failed | Successful |

Capacity measurements were recorded
before retrying the health.log write.

## Preventive Improvements

- Monitor filesystem capacity.
- Monitor inode utilization.
- Establish filesystem alert thresholds.
- Implement appropriate log rotation.
- Investigate unexpected file growth.
- Verify file ownership before removal.
- Investigate deleted files held open
  by running processes when necessary.

## Lessons Learned

- df reports filesystem capacity.
- du identifies storage consumers.
- df -i reports inode availability.
- A filesystem can run out of data
  capacity without exhausting inodes.
- Failed writes can leave partial files.
- File creation and data writes are
  separate operations.
- tmpfs uses memory-backed storage.


## Final Recovery Verification

Recovery was verified on December 24, 2026,
at 11:26:21 UTC.

- Filesystem utilization: 22%
- Available capacity: approximately 50 MiB
- Inode utilization: 1%
- health.log logical size: 25 bytes
- health.log allocated space: 4 KiB
- Previously failed write operation: successful
- Nginx service: active
- HTTP response: 200 OK

## Final Status

Filesystem capacity was recovered and
successful write operations were restored.

Nginx remained operational during all
recorded application checks.

Manual unmount and cleanup were not
verified before the last recorded session.

No production systems were affected.

No production systems were affected.
