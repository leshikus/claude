# Scripts catalog

One line per script: path, what it does, whether it reads or changes something, skill. The rules are in `generic.md`, section "Scripts". This repository is public: do not write secret values, account or instance IDs, or SSM parameter paths here.

Skill: none for every script below. A skill is created only when a script must be written a second time.

## Release recovery, 2026-11

- `~/tmp/robot-token-check.sh` — reads the release robot token from SSM and prints its GitHub user, repository permissions and branch protection. Reads only.
- `~/tmp/force-push-release.sh` — force-pushes `rebased/<branch>` to the public release branch with the robot token and a lease. Changes the public repository.
- `~/tmp/backport-131375.sh` — cherry-picks the merged PR 131375 onto older release branches with the robot token and opens the PRs. Without `--apply` it prints the plan; with it, it changes.
- `~/tmp/release-after-ci.sh` — waits for the `Build` and `Sign macOS` jobs of `ReleaseBranchCI` for a SHA, then dispatches `CreateRelease` for it. Changes the public repository. Similar to `enable-after-26.9.sh`.
- `~/tmp/enable-after-26.9.sh` — waits for a `CreateRelease` run and for the merge of a PR, then enables `AutoReleases` and `WeeklyOfficialDocker`. Changes workflow states. Similar to `release-after-ci.sh`.
- `/tmp/rb.sh` — rebases a public release branch onto its internal branch and resolves the known conflicts. Local only.
- `/tmp/keep_both.py` — keeps both sides of every conflict hunk in a file. Local only.

## Release artifacts and reports in S3

- `~/tmp/check_builds_retention.sh` — prints lifecycle, versioning, object lock, replication and tags of the `clickhouse-builds` bucket. Reads only.
- `~/tmp/praktika_public_logs.sh` — prints the public-access settings and policy of the `clickhouse-builds` and `clickhouse-test-reports` buckets. Reads only.
- `~/tmp/find_release_buckets.sh` — searches the builds bucket for the artifacts of the releases in its list (branch and SHA). Reads only.
- `~/tmp/list_release_artifacts.sh` — lists the packages under `REFs/<branch>/<sha>/` for the releases in its list. Reads only.
- `~/tmp/recheck_destinations.sh` — lists `<branch>/<arch>/` in the builds bucket for the release branches. Reads only.
- `~/tmp/verify_release_copy.sh` — checks the copy of release artifacts under `release/` in the builds bucket. Reads only.
- `~/tmp/copy_release_artifacts.sh` — copies release artifacts in S3 for the listed branches and SHAs. Dry run unless `APPLY=1`; with it, it changes.
- `~/tmp/list_reports.sh` — lists the `result_*` objects of the listed SHAs in `clickhouse-test-reports` into `~/tmp/s3_results.tsv`. Reads AWS only, writes a local file.
- `~/tmp/delete_reports.sh` — deletes the report objects listed in `~/tmp/s3_results.tsv`. Only with `--delete` it changes.
- `~/tmp/verify_release.sh` — checks one release of the internal repository: the run, the tag object, the commit and the previous public tag. Usage: `<branch> <tag> <commit> <run_id> <prev_public_tag>`. Reads only.

## AMI and Image Builder

- `~/tmp/ami-chain.sh` — lists the `ubuntu_ci_image_*` Image Builder pipelines and their recent builds. Reads only.
- `~/tmp/ami-failure.sh` — prints the SSM command result and the Image Builder log of one failed AMI build. Reads only.
- `~/tmp/ami-instance-logs.sh` — shows the newest runner instances with their AMI and the newest cloud-init log streams. Reads only.
- `~/tmp/old-ami-instances.sh` — finds runner instances that run an AMI older than the newest `ubuntu_ci_image_*`. Reads only.
- `~/tmp/start-ami-pipelines.sh` — lists the AMI pipelines. With the argument `start` it starts one build per pipeline and changes. Replaced by the skill `ami-pipelines`.
- `~/.claude/skills/ami-pipelines/scripts/ami_pipelines.sh` — lists the Image Builder pipelines with a name prefix, their recipe and newest images. Reads only; with `start` it starts one build per pipeline and changes. Skill: `ami-pipelines`.
- `~/tmp/imagebuilder-quota.sh` — lists the Image Builder launch-template quotas. With a value as argument it requests an increase and changes.

## Runner fleet, autoscaling and quotas

- `~/.claude/skills/cloudwatch-logs-grep/scripts/cw_grep.sh` — searches a CloudWatch log group for a filter pattern in the last N minutes in the listed regions and prints stream, time and message. Reads only. Skill: `cloudwatch-logs-grep`.
- `~/tmp/autoscale_lambda.sh` — shows the trigger rules and the logs of the autoscale lambda for several runner types. Reads only.
- `~/tmp/check_autoscale_lambda.sh` — shows the last change of the autoscale lambda and the recent errors, throttling and timeouts in its log. Reads only.
- `~/tmp/cancel_lambda_logs.sh` — reads the last 24 hours of the log of the job-cancel lambda. Reads only.
- `~/tmp/webhook_vs_runners.sh` — compares the workflow-job webhook events with the runners of the last 3 hours. Reads only.
- `~/tmp/runner-failures.sh` — lists runner instances with failure phrases in the cloud-init log of the last N minutes (default 10). Reads only.
- `~/tmp/runner-health.sh` — counts runner instances by health phrase in the cloud-init log of the last N minutes (default 30). Reads only.
- `~/tmp/runner_boot_loop.sh` — counts boots per instance in the last hour with CloudWatch Insights; more than one means a reboot. Reads only.
- `~/tmp/runner_dispatch.sh` — summarises job dispatch to runners in the last 3 hours, Mac instances included. Reads only.
- `~/tmp/runner_type_outcome.sh` — outcome per runner type in the last hour; writes its results to `~/tmp/outcome`. Reads AWS only.
- `~/tmp/runner_types.sh` — instance counts per runner type in the last hour. Reads only.
- `~/tmp/failure-cause.sh` — shows the cloud-init log around a runner failure to find the cause. Reads only.
- `~/tmp/first-failure.sh` — finds the first matches of failure phrases in the cloud-init log from a fixed start time. Reads only.
- `~/tmp/recovery_series.sh` — time series of runner recovery in the last 2 hours. Reads only.
- `~/tmp/vcpu_quota.sh` — shows the EC2 vCPU quotas and the usage of the autoscaling groups. Reads only.
- `~/tmp/cw-config-get.sh` — saves the CloudWatch agent config from SSM to `~/tmp/cw-config.json` and prints it. Reads AWS only, writes a local file.
- `~/repos/ClickHouse-private/tmp/ext4_fsync_trial.sh` — snippet for `ssm_run.sh` on one idle Linux runner: 7 interleaved rounds of root `fsync` and create+fsync time with barriers on and with `nobarrier`; prints median, min and max per state and restores `barrier=1`. Aborts when a job runs. Changes a host briefly. Skill: `mac-host-ssm` (the runner script).
- `~/repos/ClickHouse-private/tmp/ext4_component_apply.sh` — snippet for `ssm_run.sh`: runs the exact command of the `praktika-fast-ext4` Image Builder component (generated from its code): `tune2fs -o journal_data_writeback` on the root device and `nobarrier` in `/etc/fstab`. Changes a host persistently. Skill: `mac-host-ssm` (the runner script).
- `~/repos/ClickHouse-private/tmp/ext4_component_verify.sh` — snippet for `ssm_run.sh`: prints the root mount options, `/proc/mounts` line and `fstab` root line, to check the result after a reboot. Reads only. Skill: `mac-host-ssm`.
- `~/repos/ClickHouse-private/tmp/ext4_shutdown.sh` — snippet for `ssm_run.sh`: runs `shutdown -h now` on a host. Stops a host. Skill: `mac-host-ssm`.
- `~/repos/ClickHouse-private/tmp/ext4_modes_trial.sh` — snippet for `ssm_run.sh` on a fresh instance with a spare 50 GiB volume: formats it, then runs 8 rotated rounds over four mounts of the same volume in one boot (`data=ordered|writeback` x `barrier|nobarrier`) and prints the write cache and FUA flags of the volume, the mount options of each state and the median, min and max of `fsync` times. Changes the spare volume only. Used by `ext4_trial_instance.sh` with `MODES=1 EXTRA_GB=50`. Skill: `mac-host-ssm`.
- `~/repos/ClickHouse-private/tmp/ext4_bigfile_trial.sh` — snippet for `ssm_run.sh` on a fresh instance with a spare 50 GiB volume: with dirty pages capped at 256 MiB, writes a 4 GiB file (fdatasync) and 1 GiB in 1 MiB dsync writes under four ext4 states in 4 rotated rounds and prints the mount options of each state and the median, min and max in ms; restores the `vm.dirty_*` settings. Changes the spare volume and kernel settings of a fresh host. Used by `ext4_trial_instance.sh` with `MODES=bigfile EXTRA_GB=50`. Skill: `mac-host-ssm`.
- `~/repos/ClickHouse-private/tmp/ext4_build_probe.sh` — snippet for `ssm_run.sh` on a fresh runner instance: prints CPU, memory, disk, access to GitHub and Docker Hub, pulls `clickhouse/binary-builder:latest` and prints its compiler, `cmake` and `ninja` versions and any compiler cache variables. Pulls one image. Used by `ext4_trial_instance.sh` with `MODES=probe`. Skill: `mac-host-ssm`.
- `~/repos/ClickHouse-private/tmp/ext4_build_trial.sh` — snippet for `ssm_run.sh` on a fresh runner instance with a spare 150 GiB volume: clones ClickHouse, configures it in the `clickhouse/binary-builder` image with the compiler cache disabled, then compiles a fixed list of 400 objects under four ext4 states in 2 rotated rounds and prints the seconds. Runs about 2 hours. Changes the spare volume and pulls an image. Used by `ext4_trial_instance.sh` with `MODES=build EXTRA_GB=150`. Skill: `mac-host-ssm`.
- `~/repos/ClickHouse-private/tmp/ext4_trial_terminate.sh` — prints the state of the given instances, terminates them and prints the state again. Takes the region from the environment and the instance IDs as arguments. Terminates instances; the AWS guard may block it inside a Claude Code session.
- `~/repos/ClickHouse-private/tmp/ext4_trial_check.sh` — prints the state of the given instances, of all instances tagged `Name=ext4-trial` that are not terminated, and the unattached volumes of 50 and 200 GiB. Takes the region from the environment and the instance IDs as arguments. Reads only.
- `~/repos/ClickHouse-private/tmp/ext4_trial_instance.sh` — launches one instance (from `AMI` or the newest AMI with a name prefix) with shutdown behaviour `terminate`, runs `ext4_fsync_trial.sh`, `ext4_component_apply.sh`, a reboot, `ext4_component_verify.sh` and the benchmark again through `ssm_run.sh`, then shuts the instance down with `ext4_shutdown.sh` on exit (unless `KEEP=1`). Takes the region, subnet, security group, instance profile and type from the environment. Creates an instance. `MODES=modes|bigfile|all EXTRA_GB=50` runs the same-boot comparison on a spare volume instead.
- `~/repos/ClickHouse-private/tmp/ext4_trial_params.sh` — prints the subnets, launch template, security groups, instance profile and AMI of the autoscaling groups whose name contains a pool name. Takes the region and the pool name from the environment. Reads only.

## CI orchestration and statistics (profile `CICDAdmin`)

- `~/tmp/ci_diag.sh` — lists the CI lambdas and the depth of the SQS queues. Reads only.
- `~/tmp/ci_orch_logs.sh` — reads the controller log group for "check update for" warnings of the last 3 days. Reads only.
- `~/tmp/ci_orch_logs2.sh` — counts events per hour and shows the recycle exception text in the controller log. Reads only.
- `~/tmp/ci_sql.sh` — shows the on-demand vCPU in use and queries the CI statistics database through a connection from SSM. Reads only.

## Mac hosts: read-only checks

- `~/repos/ClickHouse-private/tmp/classify_mac_jobs.py` — helper of `mac_ssd_report.sh`: downloads the first 150 KB of each macOS Fast test job log and classifies the job by host memory and work directory. Reads public data only.
- `~/repos/ClickHouse-private/tmp/mac_host_compare.py` — compares per-test durations of the macOS Fast test across M2 Pro, M4 and M4 Pro hosts from the public CI database, for the EBS jobs in `tmp/cidb/classified.tsv`. Reads public data only.
- `~/repos/ClickHouse-private/tmp/mac_ssd_report.sh` — reads the public CI database and the job logs of the macOS Fast test since 2026-11-18, and prints the duration by host memory (M4, M2 Pro, M4 Pro) and work directory (EBS or SSD). Reads public data only, no AWS credentials.
- `~/.claude/skills/mac-host-ssm/scripts/ssm_run.sh` — runs a shell snippet file on one or more Mac hosts through SSM as root and prints the status, stdout and stderr. Reads or changes, as the snippet does. Skill: `mac-host-ssm`.
- `~/.claude/skills/mac-host-ssm/scripts/ssm_diagnose.sh` — prints EC2 network and profile data, SSM registration, recent command status, the SSM IAM simulation and the VPC endpoints of the listed hosts, to find why a host stays Pending. Reads only. Skill: `mac-host-ssm`.
- `~/.claude/skills/mac-host-ssm/scripts/ssm_history.sh` — prints the State Manager associations of the listed hosts and the CloudTrail write events by source and name in a time window for their regions and `us-east-1`. Reads only. Skill: `mac-host-ssm`.
- `~/.claude/skills/mac-host-ssm/scripts/host_state.sh` — prints the EC2 type, state, image and launch time and the SSM ping status of the listed Mac hosts. Reads only. Skill: `mac-host-ssm`.
- `~/repos/ClickHouse-private/tmp/ssd_detail.sh` — snippet for `ssm_run.sh`: prints mount, owner, file system and content of the instance store volume `/Volumes/ephemeral0`. Reads only. Skill: `mac-host-ssm`.
- `~/repos/ClickHouse-private/tmp/ssd_user_check.sh` — snippet for `ssm_run.sh`: creates the runner directory on `/Volumes/ephemeral0`, writes and reads a file there as `ec2-user`, and removes it. Changes a host briefly. Skill: `mac-host-ssm`.
- `~/repos/ClickHouse-private/tmp/ssd_bench.sh` — snippet for `ssm_run.sh`: writes and reads 2 GiB and 20000 small files on the EBS root and on `/Volumes/ephemeral0`, then removes them. Aborts when a job runs. Changes a host temporarily. Skill: `mac-host-ssm`.
- `~/repos/ClickHouse-private/tmp/ssd_probe.sh` — snippet for `ssm_run.sh`: prints the model, the physical disks, the NVMe devices and the free space of a Mac host. Reads only. Skill: `mac-host-ssm`.
- `~/tmp/check_m4_macs.sh` — lists dedicated Mac M4 hosts in all regions. Reads only.
- `~/tmp/macos-queue.sh` — lists Mac instances in three US regions. Reads only.
- `~/tmp/macos-sydney.sh` — lists Mac instances and hosts in `ap-southeast-2`. Reads only.
- `~/tmp/macos-logs.sh` — lists the cloud-init log streams of two Mac instances. Reads only.
- `~/tmp/macos-fail.sh` — saves the first "Error while running module [ExecuteUserData]" event of a host to `~/tmp/macos-fail.txt`. Reads AWS only.
- `~/tmp/macos-fail2.sh` — saves the cloud-init log of a host from a fixed time to `~/tmp/macos-fail2.txt`. Reads AWS only.
- `~/tmp/macos-recheck.sh` — rechecks the cloud-init log of a host for failure phrases of the last 30 minutes. Reads only.
- `~/tmp/macos-version.sh` — compares the `runner-init.py` version in S3 with the version a host logs. Reads only.
- `~/tmp/macos-test-hosts.sh` — shows the SSM state and recent logs of the two Mac test hosts. Reads only.
- `~/tmp/macos-use1-logs.sh` — saves the cloud-init logs of four `us-east-1` Mac hosts to `~/tmp`. Reads AWS only.
- `~/tmp/macos-reboots.sh` — looks up reboot, stop, start, terminate and send-command events of the last 6 hours in CloudTrail. Reads only.
- `~/tmp/macos-deploy-a.sh` — prints the remote `runner-init.py` version, downloads the macOS init script from S3 to `~/tmp/macos-v80.py` and finds the region of a host. Reads AWS only.
- `~/tmp/macos-deploy-a2.sh` — checks the state and the SSM registration of a host in four regions. Reads only.
- `~/tmp/reboots.sh` — runs `last reboot` on all running `mac2-m2pro` hosts through SSM and prints the output. Reads only. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-boot.sh` — shows the last reboots of a host through SSM. Reads only. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-hostlogs.sh` — shows uptime, the last reboots and the runner processes of a host through SSM. Reads only. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-check.sh` — runs diagnostic commands on one Mac host through SSM (time, boot time). Reads only. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-confirm.sh` — checks GitHub API rate limit, the latest runner release and the Python venv on a host through SSM. Reads only. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-initlog.sh` — shows the init log of Mac hosts through SSM. Reads only. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-module.sh` — shows the AMI and the `init.toml` module of a stable host through SSM. Reads only. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-runners.sh` — shows uptime and runner processes of Mac hosts through SSM. Reads only. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-state.sh` — shows the state of a looping and a stable Mac host through SSM. Reads only. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-fleet.sh` — shows uptime, runner listener and worker counts of the Mac fleet through SSM. Reads only. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-use1.sh` — shows boot history, runner-init processes and the init log of four `us-east-1` Mac hosts through SSM. Reads only. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-use1-python.sh` — shows the Python kegs, links and owners on the `us-east-1` Mac hosts through SSM. Reads only. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-cw-check.sh` — checks the CloudWatch agent of a Mac host and its log stream. Reads only.
- `~/tmp/macos-cw-diag.sh` — diagnoses the CloudWatch agent of a Mac host through SSM. Reads only. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-cw-diag2.sh` — second round of the CloudWatch agent diagnostics on a Mac host. Reads only.
- `~/tmp/macos-wrm-check.sh` — shows the state of the wireless-radio-mitigation daemon and its log on a host through SSM. Reads only. Replaced by the skill `mac-host-ssm`.

## Mac hosts: scripts that change a host

- `~/tmp/macos-cw-marker.sh` — appends a marker line to the host init log to check that it reaches CloudWatch. Changes a host file.
- `~/tmp/macos-chown-cellar.sh` — changes the owner of the Homebrew `Cellar` files to `ec2-user` on the listed hosts. Changes hosts.
- `~/tmp/macos-fix-brew.sh` — removes a Python keg and runs `brew cleanup` on the hosts in `ap-southeast-2`, retrying for 15 minutes. Changes hosts.
- `~/tmp/macos-fix-brew-use1.sh` — the same for four `us-east-1` hosts. Changes hosts.
- `~/tmp/macos-deploy-b.sh` — deploys a new `runner-init.py` to a host and reboots it. Changes a host.
- `~/tmp/macos-deploy-c.sh` — second version of `macos-deploy-b.sh`: deploy `runner-init.py` and reboot. Changes a host.
- `~/tmp/macos-reboot-one.sh` — reboots one Mac host through SSM and waits for it. Changes a host. Replaced by the skill `mac-host-ssm`.
- `~/tmp/macos-reboot-all.sh` — reboots the Mac hosts of a region except the busy ones. Changes hosts.
- `~/tmp/macos-reboot-test.sh` — reboots three test hosts, removes a test file and compares the state before and after. Changes hosts.
- `~/tmp/macos-wrm-deploy.sh` — installs the wireless-radio-mitigation package on a host (or on all with `--all`), checking its SHA. Changes hosts.

## GitHub and pull requests

- `~/tmp/robot5_pr_ready.sh` — marks the official-images PR 22587 ready for review with the robot-5 token. Changes the PR.
- `~/tmp/robot5_to_clipboard.sh` — copies the robot-5 token from SSM to the clipboard. Reads a secret and puts it on the clipboard; written on request, against the secret rule in `generic.md`.
- `~/tmp/watch_pr22587.sh` — waits for PR 22587 of official-images to merge or close, then plays a sound for up to an hour. Reads only.

## Python copies, not for running

- `~/tmp/prbj.py` — copy of the private `CreateReleaseBranch` job.
- `~/tmp/ri.py`, `~/tmp/runner-init.py`, `~/tmp/macos-v80.py` — local copies of versions of `runner-init.py`.
- `gradient-key-impl/scripts/small_formulas_data.py` (public repo): fits and checks exact formulas for few columns, writes exact values for few rows and the TeX tables; writes files only; no skill.

## Bootable media

- `~/tmp/write-iso-to-usb.sh` — writes an ISO to a USB disk with `dd` after checks (external, USB, label, typed confirmation). Usage: `<iso> <disk> <label>`. Changes the disk.

## Disk cleanup, 2026-11

- `~/tmp/rm-safe-clones.sh` — removes the listed clones under the current directory only if each has no changed file, no commit missing on a remote, no stash and no worktree. Without `--yes` it only reports; with it, it deletes.
- `~/.claude/skills/mac-host-capacity/scripts/mac_capacity.sh` — lists dedicated Mac hosts of all regions with type, state, zone and instance count. Reads only. Skill: `mac-host-capacity`. Replaces `~/tmp/check_m4_macs.sh`.
- `~/tmp/ami-tofu-check.sh` — takes a recipe ARN and prints the creation dates of its components and counts `tofu` lines in each component script, to see whether a recipe version has the `tofu` install. Reads only.
- `~/tmp/s3-script-grep.sh` — prints the last-modified date of an S3 text object and the lines that match a pattern. Reads only.
- `~/tmp/ami-build-poll.sh` — polls Image Builder builds by ARN every 60 s and appends their status to `~/tmp/ami-build.log` until all are final. Reads only.
- `~/tmp/runner-ami-poll.sh` — takes Image Builder build ARNs and logs every 120 s the running runner instances per runner type and AMI, marked NEW or old, to `~/tmp/runner-ami.log`. Reads only.
- `~/tmp/cw-groups.sh` — lists the CloudWatch log group names of a region with their stored bytes. Reads only.

## GitHub with a token from SSM

- `~/.claude/skills/gh-ssm-token/scripts/gh_ssm.sh` — runs one `gh` command with a GitHub token read from an SSM parameter (name and region from the environment). Changes whatever the `gh` command changes. Skill: `gh-ssm-token`; replaces the token reads in `robot-token-check.sh` and `force-push-release.sh`.
- `~/tmp/set-docker-latest.sh` — points `latest`, `latest-alpine` and `latest-distroless` of the public server and keeper images to a given version tag with `imagetools create`, then checks the digests. Docker login from an SSM parameter (name, user and region from the environment). Changes public Docker Hub tags.
- `~/tmp/deploy_runner_init.sh` — publishes `runner-init.py` to the `cloud-init/<environment>.py` S3 key with its own `--deploy` option (environment as argument); prints the local and remote versions before and after. Changes S3; every runner of that environment re-provisions itself. Similar to `macos-deploy-b.sh`.
- `~/tmp/runner_init_versions.sh` — prints the last-modified date and the `runner-init.py` version of every `cloud-init/<environment>.py` key in the bucket (bucket from the environment). Reads only.
- `~/tmp/runner_started.sh` — takes a log group, a version label (`<environment>.<version>`), minutes and a region; lists the instances that logged that runner-init version and, per instance, the runner registration, execution start and failure lines. Reads only. Similar to the skill `cloudwatch-logs-grep`.
- `~/tmp/remote_versions.sh` — prints the S3 version of `runner-init.py` for the `test`, `staging`, `production` and `macos` environments with its own `--remote-version` option. Reads only. Replaces `runner_init_versions.sh`.
- `~/tmp/diff_production.sh` — saves the S3 copy of `runner-init.py` of one environment (bucket from the environment) to `~/tmp/runner-init-<environment>-s3.py` and counts the lines that differ from the local file. Reads AWS only, writes a local file.
- `~/tmp/monitor_runners.sh` — takes a log group, a version label (`<environment>.<version>`) and a region, plus optional interval (300 s), duration (3600 s) and lookback (30 min); every interval prints how many instances of that runner-init version registered, completed a job or failed, and lists the failed and waiting ones. Reads only. Replaces `runner_started.sh` for repeated checks.
- `~/tmp/legacy-asg-explore.sh` — lists ASGs of all regions and the daily EC2 cost by service and region. Reads only.
- `~/tmp/builder-asg-explore.sh` — shows the `builder` ASGs: suspended processes, instances by launch day, scaling activities, CloudTrail changes. Reads only.
- `~/tmp/builder-logs.sh` — prints the last cloud-init log lines of the oldest and newest running `builder` ASG instances in all regions. Reads only.
- `~/tmp/builder-origin.sh` — prints CloudTrail details of ASG updates in the cost-jump window, daily `SetDesiredCapacity` calls for the `builder` ASGs and one instance. Reads only.
- `~/tmp/builder-launches.sh` — prints launches per day and launch causes of the `builder` ASGs, CloudTrail events per day on them, and daily EC2 cost by instance type. Reads only.
- `tmp/vm-host-probe.sh` (in a working directory) — on one Mac CI host, prints login sessions and launchd domains, then starts the Tart golden VM for 25 s in two contexts (plain and `launchctl asuser`). Starts and kills a VM; run through `mac-host-ssm`.
- `skills/release-failure/scripts/recover.sh` — dispatches the recovery `CreateRelease` run for a tag; changes state; skill `release-failure`
