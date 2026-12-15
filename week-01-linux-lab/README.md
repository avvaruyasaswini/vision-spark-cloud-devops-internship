# Week 01: Linux Administration & Shell Scripting

## 1. Project Overview

This project implements a daily server monitoring report using Bash scripting for a fictional college lab server.

The script collects disk usage, memory information, and application log statistics. It generates a timestamped report in text format.

## 2. Input and Output

**Input:**
- Optional application log file.
- Optional disk usage threshold (default: 80%).

**Output:**
- UTC timestamp.
- Disk capacity and usage.
- Available memory information.
- Number of ERROR and WARN entries.
- Threshold warnings and error messages.
- Timestamped report stored in the `reports/` directory.

## 3. Project Structure

```text
week-01-linux-lab/
│
├── daily-check.sh
├── sample.log
├── empty.log
├── README.md
└── reports/
    ├── daily-report-20261215-170523.txt
    ├── daily-report-20261215-170912.txt
    ├── daily-report-20261215-170918.txt
    ├── daily-report-20261215-170925.txt
    ├── daily-report-20261215-170948.txt
    ├── daily-report-20261215-170958.txt
    └── daily-report-20261215-171128.txt
```

## 4. Technologies Used

- Ubuntu Linux (WSL2)
- Bash Shell Scripting
- GNU Core Utilities
- grep
- awk
- df
- free
- tee

## 5. Execution Instructions

Run the script using:

```bash
bash daily-check.sh
```

Specify a custom log file and threshold:

```bash
bash daily-check.sh sample.log 80
```

## 6. Sample Log

The synthetic application log contains:
- 3 INFO messages
- 1 WARN message
- 2 ERROR messages

Expected results:

```text
Error Count: 2
Warning Count: 1
```

## 7. System Information Observed

Environment: Ubuntu 24.04.3 LTS on WSL2.

Observed disk usage: 1%.

Observed memory:
- Total: 6.7 GiB
- Available: approximately 5.5 GiB

These values are observations from the test machine and may change.

## 8. Test Cases and Results

| Test | Command | Actual result | Exit code |
|---|---|---|---:|
| Normal log | `bash daily-check.sh sample.log 80` | 2 errors, 1 warning | 0 |
| Empty log | `bash daily-check.sh empty.log 80` | 0 errors, 0 warnings | 0 |
| Missing log | `bash daily-check.sh missing.log 80` | Missing-file message | 3 |
| Threshold 0 | `bash daily-check.sh sample.log 0` | Disk warning | 1 |
| Threshold 1 | `bash daily-check.sh sample.log 1` | No warning; equality allowed | 0 |
| Invalid threshold | `bash daily-check.sh sample.log abc` | Validation error | 2 |

**Exit codes:**
- 0: Successful execution
- 1: Disk threshold exceeded
- 2: Invalid threshold
- 3: Log file missing

## 9. Report Permissions

Reports should have restricted permissions where supported.

Use:

```bash
chmod 640 reports/*.txt
ls -l reports/
```

Mode 640 gives the owner read/write access and the group read-only access. Others receive no permissions.

**Permission observation:** I ran `chmod 640 reports/*.txt`, but `ls -l` continued to display `-rwxrwxrwx` for the report files. The project is stored under `/mnt/c` in WSL2, where Windows filesystem permission handling can affect Linux permission changes. Therefore, the requested permission change was not reflected in the observed output.


## 10. Cron Scheduling

Proposed schedule: Run the script daily at 09:00.

```cron
0 9 * * * /bin/bash /mnt/c/Users/Yasaswini/OneDrive/YASHU/study/VisionSparkInternship/week-01-linux-lab/daily-check.sh /mnt/c/Users/Yasaswini/OneDrive/YASHU/study/VisionSparkInternship/week-01-linux-lab/sample.log 80 >> /mnt/c/Users/Yasaswini/OneDrive/YASHU/study/VisionSparkInternship/week-01-linux-lab/reports/cron.log 2>&1
```

The cron entry is proposed and does not need to be installed.

A sleeping laptop or inactive WSL environment may prevent the scheduled job from running.

## 11. SSH Key Safety

SSH uses a key pair:
- Public key: Can be shared with the server.
- Private key: Must remain secret and should never be uploaded or shared.

A compromised key should be revoked by removing its public key from the server's authorized_keys file.

## 12. Cleanup

Only temporary files created for this lab should be removed.

Do not delete system files or modify system configurations.

## 13. Conclusion

The project demonstrates basic Linux administration, Bash scripting, system monitoring, log parsing, input validation, exit status handling, report generation, and scheduling concepts.