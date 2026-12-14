# Day 3 — Upgrade Planning, Runners and Recovery

> **Today you look after the server like its administrator:** you plan a GitLab upgrade, add a runner, build a routine check list, fix five real faults, and finish with a release that a disaster takes away, so you see what a backup can and cannot save.
> **Carry-over from Day 2:** GitLab 19.4.11 is running; project `jdn/aplikasi/sistem-aduan` has its pipeline (`test`, `build`, `deploy_staging`, `deploy_production`, `release`), the masked variable `NOTIFY_TOKEN`, releases `v1.0.2` and `v1.1.0`; staging (port 8081) is on `1.1.0` and production (port 8082) on `1.0.2`.

## Before you start

> **How to read these notes**
> - **Bold** = something you click, select or press: select **Save changes**, press **Enter**.
> - `Grey` = something you look for on the screen, or type exactly: the page shows `Pipeline`, type `aminah`.

- [ ] The VM `gitlab-lab` is powered off in the VirtualBox Manager (you shut it down at the end of Day 2).
- [ ] Your laptop is plugged in and will not sleep while the course runs.
- [ ] A web browser, and PowerShell for the SSH (Secure Shell) sessions.

New words in today's notes:

| Word | Meaning |
|---|---|
| Upgrade path | The versions you must install one after another to get from your version to the target. |
| Required stop | A version on the upgrade path you cannot skip, because it runs database changes the next version needs. |
| Background migration | Database work GitLab carries on with after an upgrade. It must finish before the next upgrade. |
| Broadcast message | A banner GitLab shows to every user, for example to warn about maintenance. |
| Runner token | The secret (`glrt-…`) a runner uses to prove to GitLab who it is. |
| RPO | Recovery Point Objective: how much recent work you can afford to lose. It decides how often you back up. |

Lab sign-in details (they exist only inside the lab VM):

| Where | Username | Password |
|---|---|---|
| Ubuntu (SSH) | `latihan` | `Latihan@2026` |
| GitLab administrator | `root` | `Latihan@JDN2026` |
| GitLab lab users | `aminah`, `farid`, `siti`, `kumar` | `JDN@Lab26` |

---

## Start the day

**Goal:** bring the server back up and take today's snapshot before you change anything.

**Waiting time:** 10–15 minutes while GitLab starts.

> **Missed Day 2, or your VM is broken?** Your trainer has a ready-made VM in the state the end of Day 2 leaves it in: `gitlab-lab-hari3.ova`, on the same Google Drive link.
> 1. In the VirtualBox Manager, right-click your old **gitlab-lab**, then **Remove** > **Delete all files**.
> 2. Download `gitlab-lab-hari3.ova` (8.4 GB) and `SHA256SUMS.txt`, then check and import it exactly as in Day 1, "Before the course" (same settings: 4 CPUs, 6144 MB, Adapter 2 = Host-only Adapter).
> 3. Carry on below with the snapshot. Everything from Day 2 is already there: the pipeline, the runner `runner-lab-1`, staging and production, releases `v1.0.2` and `v1.1.0`, and the backup from Day 2.

### Take the start-of-day snapshot

1. In the VirtualBox Manager, select the **gitlab-lab** VM. It must show `Powered Off`.
2. Next to the VM name, select the menu icon, then **Snapshots**.
3. Select **Take**.
4. In **Snapshot Name**, type `Hari3-Mula`.
5. Select **OK**.

> **Snapshot first, with the VM switched off.** Today you break the server on purpose, and even delete the project. If something goes wrong that the notes do not fix, this snapshot takes you back to the start of the day in a minute.

### Start the VM and open two sessions

1. Select **gitlab-lab**, then the arrow next to **Start** > **Headless Start**.
2. Wait 10–15 minutes. GitLab shows `Waiting for GitLab to boot` (error `502`) until it is ready; that is normal.
3. In the browser, open `http://192.168.56.10`.
4. In **Username or primary email**, type `root`. In **Password**, type `Latihan@JDN2026`. Select **Sign in**.
5. On your laptop, open **PowerShell** (Start menu, type `PowerShell`, press **Enter**) and type:
   ```powershell
   ssh latihan@192.168.56.10
   ```
6. Type the password `Latihan@2026` (nothing appears while you type) and press **Enter**.

**Checkpoint ✅** You are signed in to GitLab as `root`, and your SSH prompt shows `latihan@gitlab-lab`.

---

## Topic 1 — Plan the upgrade

**Goal:** find out which version you run, which versions you must install to reach the target, and check the server is ready, so that an upgrade on your own server is safe.

> **In class you plan the upgrade but do not run it.** On a laptop the first hop alone takes about an hour, and GitLab is down for part of it. 1.6 shows what the upgrade itself looks like.

**Open:** GitLab as `root`; the SSH session as `latihan`.

### 1.1 — Read the version you run now

1. In the upper-right corner, select **Admin**.
2. In the left sidebar, select **Instance overview** > **Dashboard**.
3. Scroll down to the `Components` box. `GitLab version` shows `v19.4.11`.

   ![Admin dashboard showing GitLab 19.4.11 in the Components box](img/day3/01-01-dashboard-version.png)
4. In SSH, read the same version from the package:
   ```bash
   cat /opt/gitlab/embedded/service/gitlab-rails/VERSION
   ```
   ```text
   19.4.11
   ```

### 1.2 — Find the upgrade path

GitLab does not let you jump straight to any newer version. Some versions are required stops: each one changes the database in a way the next version expects. You must install every required stop on the way.

| You run | Required stop | Later |
|---|---|---|
| `19.4.11` | `19.5.9` | `19.6.x`, and so on |

You cannot go from 19.4 straight to 19.6: 19.5 is a required stop. The first hop is to `19.5.9`; every later hop is the same steps again, one stop at a time.

You work this out with GitLab's Upgrade Path tool (search for "GitLab upgrade path"): choose your version and the target, and it lists every stop. Always use the newest patch of each stop (`19.5.9`, not `19.5.0`).

> **Why PostgreSQL matters.** Every GitLab version works only with certain PostgreSQL versions. The GitLab package brings its own PostgreSQL (on this VM `17.12`, as you saw on Day 2), and the upgrade notes for each version say if it needs a newer one. On a server with its own separate database, check this first: an old PostgreSQL stops the upgrade.

### 1.3 — Check the server is ready

1. Disk space: each package needs room to unpack, so you want several GB free.
   ```bash
   df -h /
   ```
   ```text
   Filesystem      Size  Used Avail Use% Mounted on
   /dev/sda2        40G   16G   22G  43% /
   ```
2. Every service is running:
   ```bash
   sudo gitlab-ctl status
   ```
   Each line starts with `run:`.
3. No background migrations are still running. In GitLab, in the left sidebar, select **Monitoring** > **Background migrations**.
4. The **Queued** tab shows `0` and `No background migrations`. The other tabs, `Finalizing`, `Failed` and `Finished`, also show `0` here: nothing has run since this server was installed.

   ![Background migrations page with nothing queued](img/day3/01-02-background-migrations.png)
5. The same check in SSH, which the administrator runs again after an upgrade. It takes a few minutes:
   ```bash
   sudo gitlab-rake gitlab:background_migrations:status
   ```
   ```text
   Database: main
   ```
   Each line under `Database: main` is one migration and its status. Here there are none yet. After an upgrade, every line must say `finished` before you go on.

> **Never upgrade while background migrations are running.** The next version expects them to be finished. If you start too early, the upgrade stops with an error and the server is half upgraded.

### 1.4 — Back up before an upgrade (concept)

Straight before an upgrade, back up the data and the configuration, as you learnt on Day 2. Do not run them now: `latihan` takes today's backup in Topic 3.4.
```bash
sudo gitlab-backup create
sudo gitlab-ctl backup-etc
```
The backup name ends in `_19.4.11`. It can only be restored into 19.4.11, so it is your way back if the upgrade fails.

### 1.5 — Warn the users

1. In the left sidebar, select **Messages**.
2. Select **Add new message**.
3. In **Message**, type `GitLab upgrade today 10:30 to 11:30. GitLab will be unavailable during this time.`
4. Leave `Type` as `Banner` and `Target broadcast message` as `Show to all users on all pages`.
5. Look at `Starts at` and `Ends at`: both show the same date and time, now. A message that ends the moment it starts never shows. In the **Ends at** date, type tomorrow's date.
6. Select **Add broadcast message**.
7. GitLab shows `Security Notice`: broadcast messages can be read by anyone through the API, so never put secrets in them. Select **I understand and confirm**.
8. The banner appears at the top of every page, for every user, and the list shows it as `Active`.

   ![Broadcast message banner warning about the upgrade](img/day3/01-03-broadcast-message.png)
9. Open a private window (in Chrome or Edge press **Ctrl+Shift+N**; in Firefox **Ctrl+Shift+P**) and go to `http://192.168.56.10`. In **Username or primary email**, type `aminah`; in **Password**, type `JDN@Lab26`; select **Sign in**. `aminah` sees the banner too. Keep this private window open: `aminah` works in it in Topics 2, 4 and 5.
10. There is no upgrade today, so remove the message. Go back to the normal window, where `root` is still in the Admin area. In the left sidebar, select **Messages**. In the `Actions` column of the message, select **Delete** (the bin icon). GitLab asks `Do you really want to delete this broadcast message?`: select **Delete message**.

### 1.6 — What the upgrade itself looks like (concept)

On your own server, after 1.1–1.5, the upgrade to the next stop is:

| Step | Command or page | What you see |
|---|---|---|
| 1. Release the hold | `sudo apt-mark unhold gitlab-ce` | `Canceled hold on gitlab-ce.` |
| 2. Install the package | `sudo apt-get install gitlab-ce=19.5.9-ce.0` (or `sudo dpkg -i <file>.deb` without internet) | The package first backs up the database and `/etc/gitlab` itself, then stops GitLab (`502` in the browser), changes the database, and ends with `Upgrade complete!` |
| 3. Hold it again | `sudo apt-mark hold gitlab-ce` | — |
| 4. Check the version | **Admin** > **Instance overview** > **Dashboard** | `GitLab version` shows the new version |
| 5. Wait for background migrations | **Admin** > **Monitoring** > **Background migrations** | `Queued` is `0`, nothing under `Failed` |
| 6. Check the work still runs | **Build** > **Pipelines** > **New pipeline** | `Passed` |
| 7. Update the runners | the `gitlab-runner` package, same first two numbers as GitLab | **Admin** > **CI/CD** > **Runners** shows the new version |
| 8. Back up again | `sudo gitlab-backup create` | a name ending in the new version |

> **Measured on the lab VM:** the hop 19.4.11 → 19.5.9 took about an hour, and GitLab was down (`502`) for the last 25–30 minutes. Plan a maintenance window longer than you think you need.

> **Why back up again in step 8?** A backup restores only into the same version. After the upgrade, every older backup says `19.4.11` and is useless for a restore.

**Checkpoint ✅** You can explain why the path goes `19.4.11` → `19.5.9`, nothing is queued under background migrations, `aminah` saw the banner, and you can list the upgrade steps in order.

---

## Topic 2 — Look after the runners

**Goal:** add a second runner to the project, register it on the server, and pause and resume it.

**Open:** the private window where `aminah` is signed in (1.5 step 9; if you closed it, open a new private window and sign in as `aminah` with `JDN@Lab26`); the SSH session as `latihan`.

### 2.1 — Create a runner in GitLab

1. In the private window (as `aminah`), open `http://192.168.56.10/jdn/aplikasi/sistem-aduan`. In the left sidebar, select **Settings** > **CI/CD**.
2. Next to **Runners**, select **Expand**. Under `Available Runners` there are four tabs: `Assigned project runners` (empty: `This project does not have any project runners yet`), `Other available project runners`, `Group` and `Instance`. Select **Instance**: `runner-lab-1` is there. It serves every project on this GitLab.

   > **`Something went wrong while fetching runner data`?** GitLab has only just started. Wait a minute and refresh the page.
3. Select **Create project runner**. A project runner serves only this project.
4. In **Tags**, type `vm`. Select the **Run untagged jobs** box: it starts empty, and without it the runner takes only jobs tagged `vm`.
5. In **Runner description**, type `runner-lab-2`. Leave **Paused**, **Protected** and **Lock to current projects** empty.

   ![Create project runner form with tag vm, Run untagged jobs ticked and description runner-lab-2](img/day3/02-01-create-runner-form.png)
6. Scroll down and select **Create runner**.
7. GitLab shows `Runner created.` and `Register "runner-lab-2" runner`. Leave **Linux** selected. Under `Step 1` is a command with the runner token (`glrt-…`). Select the copy icon next to it.

   ![Register runner page; the token is hidden here](img/day3/02-02-register-runner.png)

> **The token is a secret.** Anyone with it can register a runner to your project and see the jobs it runs. GitLab shows it only on this page, for a short time; after `latihan` registers the runner on the server, it lives only in the runner's `config.toml`. Leave this page open until 2.2 is done.

### 2.2 — Register the runner on the server

1. In SSH, start the registration, pasting the token `aminah` copied in 2.1 (in PowerShell, right-click pastes):
   ```bash
   sudo gitlab-runner register --url http://192.168.56.10 --token glrt-<your token>
   ```
2. Answer the three questions:

   | It asks | You type |
   |---|---|
   | `Enter the GitLab instance URL` `[http://192.168.56.10]:` | nothing, press **Enter** (the value in brackets is used) |
   | `Enter a name for the runner. This is stored only in the local config.toml file:` `[gitlab-lab]:` | `runner-lab-2` |
   | `Enter an executor: custom, instance, docker, … shell, …` | `shell` |

   Between the first and second question it prints `Verifying runner... is valid`: GitLab accepted the token. At the end:
   ```text
   Runner registered successfully. Feel free to start it, but if it's running already the config should be automatically reloaded!

   Configuration (with the authentication token) was saved in "/etc/gitlab-runner/config.toml"
   ```
   > **`shell`** means jobs run as plain commands on this server, as the user `gitlab-runner`, the same as `runner-lab-1`.
3. List the runners on this server:
   ```bash
   sudo gitlab-runner list
   ```
   ```text
   runner-lab-1          Executor=shell Token=glrt-… URL=http://192.168.56.10
   runner-lab-2          Executor=shell Token=glrt-… URL=http://192.168.56.10
   ```
   Both runners live in one program, `gitlab-runner`, and one file, `config.toml`.
4. Check that GitLab accepts both:
   ```bash
   sudo gitlab-runner verify
   ```
   ```text
   Verifying runner... is valid    runner=r_Wjzh4Vr runner_name=runner-lab-1
   Verifying runner... is valid    runner=9T2i_nEOQ runner_name=runner-lab-2
   ```
   The `runner=` codes on your VM are different.
5. Back on the register page in GitLab, scroll to the bottom: it now shows `You've registered a new runner!` and `Your runner is online and ready to run jobs.` Select **View runners**.

6. On the `Assigned project runners` tab, `runner-lab-2` shows `Online` and `Idle`, with `Version 19.4.6`, the tag `vm`, and the owner `sistem-aduan`.

   ![runner-lab-2 online on the Assigned project runners tab](img/day3/02-03-runner-online.png)

### 2.3 — Pause and resume a runner

You pause a runner when you need to work on its server: it stops taking new jobs, and the other runner carries on.

1. On the right of the `runner-lab-2` row, select **Pause** (the ⏸ icon). The status adds `Paused`, and the icon changes to ▶.

   ![runner-lab-2 shown as Paused, with the Resume icon](img/day3/02-04-runner-paused.png)
2. Select **Resume** (the ▶ icon). `Paused` disappears and the runner takes jobs again.

**Checkpoint ✅** `sudo gitlab-runner verify` shows two runners `is valid`, and `runner-lab-2` is `Online` on the `Assigned project runners` tab.

---

## Topic 3 — Routine checks

**Goal:** learn the short list of checks that tell you a GitLab server is healthy, and turn it into your weekly routine.

**Waiting time:** about 12 minutes: the health check (about 7 minutes) and the backup (about 5 minutes).

**Open:** the SSH session as `latihan`; GitLab as `root`.

### 3.1 — Services and logs

1. Every service is running:
   ```bash
   sudo gitlab-ctl status
   ```
2. Watch a log as it is written, then stop with **Ctrl+C**:
   ```bash
   sudo gitlab-ctl tail nginx
   ```
   Refresh any GitLab page in the browser: a new line appears for each request.
3. Every service keeps its logs in its own folder:
   ```bash
   sudo ls /var/log/gitlab/
   ```
   The list has one folder per service, including `gitaly`, `gitlab-rails`, `nginx`, `postgresql`, `puma`, `reconfigure` and `sidekiq`. The ones an administrator opens most:

   | Folder | Look here when |
   |---|---|
   | `gitlab-rails/` | a page shows an error (`production.log`) |
   | `puma/` | GitLab does not load at all |
   | `sidekiq/` | emails, deploys or background work do not happen |
   | `nginx/` | you want to see every request |
   | `reconfigure/` | `gitlab-ctl reconfigure` failed |

### 3.2 — Disk and database size

1. Free disk space:
   ```bash
   df -h /
   ```
2. What uses the space:
   ```bash
   sudo du -sh /var/opt/gitlab/*
   ```
   One line per folder. The big ones on the lab VM (yours may differ a little):
   ```text
   4.8M    /var/opt/gitlab/backups
   131M    /var/opt/gitlab/gitaly
   476K    /var/opt/gitlab/git-data
   992K    /var/opt/gitlab/gitlab-rails
   404M    /var/opt/gitlab/postgresql
   10M     /var/opt/gitlab/prometheus
   ```
   `postgresql` is the database, `git-data` holds the repositories, and `backups` grows by one file every backup. On a real server, `git-data` and `backups` are the ones to watch.
3. The database size, as on Day 2:
   ```bash
   sudo gitlab-psql -c "SELECT pg_size_pretty(pg_database_size('gitlabhq_production'));"
   ```

### 3.3 — Job artifacts

Job artifacts (the builds your pipelines keep) grow quietly. Check how long GitLab keeps them.

1. As `root`, in the upper-right corner, select **Admin**. In the left sidebar, select **Settings** > **CI/CD**.
2. Next to **Continuous Integration and Deployment**, select **Expand**.
3. Scroll to `Default artifacts expiration`. It shows `30 days`. The `sistem-aduan` pipeline sets its own `expire_in: 1 week`, which overrides the 30 days for its own jobs.
4. Below it, `Keep the latest artifacts for all jobs in the latest successful pipelines` is ticked: the newest successful pipeline of each project keeps its artifacts forever. Leave both as they are.

   ![Default artifacts expiration setting](img/day3/03-01-artifacts-expiration.png)

### 3.4 — Health check and the weekly backup

1. Run GitLab's health check (about 7 minutes on the lab VM):
   ```bash
   sudo gitlab-rake gitlab:check SANITIZE=true
   ```
   Each part ends with `Finished`, for example `Checking GitLab App ... Finished`. Read the lines above each: they end `yes`, `OK` or `skipped`. Some lines ask whether a problem exists. For those, `no` is the healthy answer, for example `Database contains orphaned GroupMembers? ... no`.
2. Take this week's backup (about 5 minutes). You use it in Topic 5:
   ```bash
   sudo gitlab-backup create
   ```
   ```text
   ... -- Backup 1797170496_2026_12_13_19.4.11 is done.
   ```
3. Write down your backup's name (yours has different numbers): everything before `_gitlab_backup.tar`, here `1797170496_2026_12_13_19.4.11`. You need it in Topic 5.3.

### 3.5 — Your weekly check list

| Check | Command or page | Healthy when |
|---|---|---|
| Services | `sudo gitlab-ctl status` | every line starts with `run:` |
| Disk | `df -h /` | plenty free (aim for at least 20%) |
| Space users | `sudo du -sh /var/opt/gitlab/*` | no folder grows unexpectedly |
| Database size | `gitlab-psql` size query | grows slowly, no jumps |
| Health | `sudo gitlab-rake gitlab:check SANITIZE=true` | all `yes` / `OK` / `skipped` |
| Runners | **Admin** > **CI/CD** > **Runners** | all online, versions match GitLab |
| Background migrations | **Admin** > **Monitoring** > **Background migrations** | nothing failed |
| Backup | `sudo ls -lh /var/opt/gitlab/backups/` | a new file this week, copied off the server |

**Checkpoint ✅** `gitlab:check` passes, and a new backup ending in `_19.4.11` is in `/var/opt/gitlab/backups/`.

---

## Topic 4 — Troubleshooting

**Goal:** use the checks from Topic 3 to find and fix five problems that really happen on GitLab servers.

**Waiting time:** about 15 minutes: the fault 4 script runs 5–10 minutes (read 4.5 while you wait), and GitLab needs 2–5 minutes to come back after fault 3.

**Open:** the SSH session as `latihan`; GitLab as `root`, and as `aminah` in a private browser window.

The trainer's script breaks one thing at a time. It tells you only that something is broken: you find out what. Work through each fault: symptom → look → fix → confirm.

> **Stuck?** `sudo /opt/lab/fault.sh reset` puts all five faults right.

### 4.1 — Fault 1

1. In SSH:
   ```bash
   sudo /opt/lab/fault.sh 1
   ```
2. As `aminah`, start a new pipeline:
   - Open `http://192.168.56.10/jdn/aplikasi/sistem-aduan`.
   - In the left sidebar, select **Build** > **Pipelines**.
   - In the upper-right corner, select **New pipeline**. A form opens with the branch `main`.
   - At the bottom of the form, select **New pipeline**.
3. The symptom: the pipeline stays `Pending`. Select the `test` job: `This job has not started yet` and `This job is in pending state and is waiting to be picked by a runner`.

   ![test job page: This job has not started yet](img/day3/04-01-job-pending.png)
4. Look: which program runs jobs? Check it:
   ```bash
   sudo gitlab-runner status
   ```
   ```text
   gitlab-runner: Service has stopped
   ```
   Both runners are inside this one program, so neither can take the job.
5. Fix:
   ```bash
   sudo systemctl start gitlab-runner
   sudo gitlab-runner status
   ```
   ```text
   gitlab-runner: Service is running
   ```
6. Confirm: refresh the job page. Within a minute the job starts by itself (you do not run it again), and a few minutes later the pipeline shows `Passed`.

### 4.2 — Fault 2

1. In SSH:
   ```bash
   sudo /opt/lab/fault.sh 2
   ```
2. As `aminah`, find the Day 2 production deploy of `v1.1.0`:
   - In the left sidebar, select **Build** > **Pipelines**.
   - Find the row whose branch or tag column shows `v1.1.0` (scroll down if needed). Select its status badge.
   - Select the **deploy_production** job. It shows `Passed` from Day 2.
3. Deploy it again: in the upper-right corner, select **Retry** (the circular arrows).
4. The symptom: after a minute the job shows `Failed` and `The deployment of this job to production did not succeed.` The end of the log:
   ```text
   Deploy versi 1.1.0 ke production: /srv/sistem-aduan/production/releases/1.1.0
   rm: cannot remove '/srv/sistem-aduan/production/releases/1.1.0': Permission denied
   ERROR: Job failed: exit status 1
   ```

   ![deploy_production job log ending in Permission denied](img/day3/04-02-deploy-permission-denied.png)
5. Look: the job runs as the user `gitlab-runner`. Who owns the folders it writes to?
   ```bash
   ls -ld /srv/sistem-aduan/production /srv/sistem-aduan/production/releases
   ```
   ```text
   drwxr-xr-x 3 root root 4096 ... /srv/sistem-aduan/production
   drwxr-xr-x 5 root root 4096 ... /srv/sistem-aduan/production/releases
   ```
   Owner `root`, and only the owner may write (`rwx` for the owner, `r-x` for everyone else).
6. Fix: give the folders back to the runner's user, and check:
   ```bash
   sudo chown -R gitlab-runner:gitlab-runner /srv/sistem-aduan/production
   ls -ld /srv/sistem-aduan/production /srv/sistem-aduan/production/releases
   ```
   Both lines now show `gitlab-runner gitlab-runner`.
7. Confirm: on the failed job, select **Retry** again. It shows `Passed`.

> **After this fault, production runs `1.1.0` again** (on Day 2 `aminah` rolled it back to `1.0.2`). That is fine: Topic 5 deploys `1.2.0`.

### 4.3 — Fault 3

1. In SSH:
   ```bash
   sudo /opt/lab/fault.sh 3
   ```
2. Refresh GitLab in the browser. The symptom: `HTTP 502: Waiting for GitLab to boot`. The page reloads by itself every 5 seconds, but it never comes back.

   ![HTTP 502: Waiting for GitLab to boot](img/day3/04-03-error-502.png)

   > **You saw this page every morning while GitLab started.** Then it went away after a few minutes. If it stays for much longer, something is wrong.
3. Look:
   ```bash
   sudo gitlab-ctl status
   ```
   Every line starts with `run:`, except one:
   ```text
   down: puma: 17s, normally up; run: log: (pid 821) 5499s
   ```
   Puma is the part of GitLab that answers web pages. Without it, nginx has nobody to pass the browser's request to, so it answers `502`.
4. Fix:
   ```bash
   sudo gitlab-ctl start puma
   ```
   ```text
   ok: run: puma: (pid 4435) 0s
   ```
5. Confirm: after 2–5 minutes the `502` page turns back into GitLab by itself.

### 4.4 — Fault 4

1. In SSH:
   ```bash
   sudo /opt/lab/fault.sh 4
   ```
   > **This one takes 5–10 minutes** and prints nothing until it is done. Leave it running, and read 4.5 while you wait.
2. Wait until the script finishes and the prompt `latihan@gitlab-lab:~$` comes back. The symptom: `farid` reports he cannot sign in (you do not need to sign in as him). When he tries, GitLab says `Your account has been blocked. Please contact your GitLab administrator if you think this is an error.`
3. Look: as `root`, in the upper-right corner, select **Admin**. In the left sidebar, select **Instance overview** > **Users**. In the search box, type `farid` and press **Enter**. Under his name, `farid@jdn.lab` has a red `Blocked` label.

   ![farid shown as Blocked in the Admin users list](img/day3/04-04-user-blocked.png)
4. Fix: on the right of `farid`'s row, select the menu icon (⋮), then **Unblock**. GitLab asks `Unblock user Farid?`: select **Unblock**.

   > **Careful in this menu.** Below **Unblock** are **Delete user** and **Delete user and contributions**, in red. Those cannot be undone.
5. Confirm: the `Blocked` label is gone.

> **Why would a user be blocked?** Usually an administrator did it, for example when someone left the team. Find out why before you unblock. (Too many wrong passwords does not block a user: GitLab only locks the account for a few minutes.)

### 4.5 — Fault 5

1. In SSH:
   ```bash
   sudo /opt/lab/fault.sh 5
   ```
2. The symptom: GitLab still works, but the disk is almost full:
   ```bash
   df -h /
   ```
   ```text
   Filesystem      Size  Used Avail Use% Mounted on
   /dev/sda2        40G   35G  2.1G  95% /
   ```
   This morning it was about `44%`. A full disk stops the database, backups and uploads, so this is urgent even though nothing is broken yet.
3. Look: find the folder that grew, one level at a time. Start in GitLab's data folder; `sort -h` puts the biggest last:
   ```bash
   sudo du -sh /var/opt/gitlab/* | sort -h | tail -4
   ```
   ```text
   10M     /var/opt/gitlab/prometheus
   131M    /var/opt/gitlab/gitaly
   403M    /var/opt/gitlab/postgresql
   20G     /var/opt/gitlab/gitlab-rails
   ```
   `gitlab-rails` was under 1 MB in Topic 3.2. Go one level down:
   ```bash
   sudo du -sh /var/opt/gitlab/gitlab-rails/* | sort -h | tail -4
   ```
   ```text
   52K     /var/opt/gitlab/gitlab-rails/uploads
   84K     /var/opt/gitlab/gitlab-rails/etc
   840K    /var/opt/gitlab/gitlab-rails/shared
   20G     /var/opt/gitlab/gitlab-rails/tmp-export
   ```
   And look inside:
   ```bash
   sudo ls -lh /var/opt/gitlab/gitlab-rails/tmp-export
   ```
   ```text
   -rw-r--r-- 1 root root 19G Dec 13 22:52 export-cache.tar
   ```
4. Fix: delete that one file:
   ```bash
   sudo rm /var/opt/gitlab/gitlab-rails/tmp-export/export-cache.tar
   ```
   > **On a real server, never delete what you do not understand.** Here the trainer told you the file is junk. On your own server, first find out what made the file (a forgotten export, a log that never rotates) and fix that, or it fills the disk again.
5. Confirm: `df -h /` shows the free space back (about `44%`).

**Checkpoint ✅** All five faults are fixed: the runner is running, production deploys work, GitLab loads, `farid` is active, and the disk has its free space back.

---

## Topic 5 — Final exercise: a release, then a disaster

**Goal:** release `v1.2.0` from start to finish on your own, then lose the project and recover it from the backup, and see what the backup could not save.

**Waiting time:** about 35 minutes: eight pipeline runs (1–2 minutes each, for the release and again for the re-release), the disaster script (about 5 minutes), the restore (about 8 minutes) and the restart (about 5 minutes of `502`).

**Open:** GitLab as `aminah`; the SSH session as `latihan`.

### 5.1 — Release v1.2.0

Users asked for a new complaint category, `Perkakasan` (hardware). `aminah` does the whole release, the same way as on Day 2.

**Make the branch**

1. As `aminah`, open `http://192.168.56.10/jdn/aplikasi/sistem-aduan`.
2. In the left sidebar, select **Code** > **Branches**.
3. Select **New branch**.
4. In **Branch name**, type `feature/hardware-category`. Leave **Create from** as `main`.
5. Select **Create branch**.

**Add the category in `index.html`**

6. In the left sidebar, select **Code** > **Repository**.
7. Look at the branch selector above the files. If it shows `main`, select it and choose **feature/hardware-category**.
8. In the file list, select **index.html**, then **Edit** > **Edit single file**.
9. Find this line (about line 33):
   ```html
           <option value="akaun">Akaun</option>
   ```
10. Click at the end of that line, press **Enter**, and paste:
    ```html
            <option value="perkakasan">Perkakasan</option>
    ```
11. Select **Commit changes**.
12. In **Commit message**, type `Add Perkakasan category`.
13. Keep `Commit to the current feature/hardware-category branch`. Select **Commit changes**.

**Raise the version in `VERSION`**

14. In the left sidebar, select **Code** > **Repository**. Check that the branch selector shows `feature/hardware-category`; if it shows `main`, choose **feature/hardware-category**.
15. Select **VERSION**, then **Edit** > **Edit single file**.
16. Replace the version in the file with `1.2.0`.
17. Select **Commit changes**. In **Commit message**, type `Bump version to 1.2.0`.
18. Keep `Commit to the current feature/hardware-category branch`. Select **Commit changes**.

**Add the entry in `CHANGELOG.md`**

19. In the left sidebar, select **Code** > **Repository**. Check the branch selector shows `feature/hardware-category`.
20. Select **CHANGELOG.md**, then **Edit** > **Edit single file**.
21. Find the newest entry: the first line that starts with `## [`.
22. Click just before the `#` at the start of that line, and paste:
    ```markdown
    ## [1.2.0] - Kategori Perkakasan
    ```
23. Press **Enter** twice. The old entry moves down, with an empty line between the two.
24. Select **Commit changes**. In **Commit message**, type `Update changelog for 1.2.0`.
25. Keep `Commit to the current feature/hardware-category branch`. Select **Commit changes**.

**Open the merge request and merge**

26. In the left sidebar, select **Code** > **Merge requests**.
27. In the banner `You pushed to feature/hardware-category`, select **Create merge request**.
28. On the `New merge request` form, leave `Assignee` and `Reviewer` empty (they show `Unassigned`), then select **Create merge request**.
29. Select the **Changes** tab. It shows three files: `index.html`, `VERSION` and `CHANGELOG.md`.
30. Select the **Overview** tab. Wait until it shows `Pipeline #… passed`.
31. Select **Merge**. If the button says **Set to auto-merge**, select it: GitLab merges when the pipeline passes.

**Check staging**

32. In the left sidebar, select **Build** > **Pipelines**. Wait until the top row, on `main`, shows `Passed`.
33. Open a new browser tab and go to `http://192.168.56.10:8081`. The footer shows `Versi 1.2.0`, and the `Kategori` list has `Perkakasan`.

**Tag and deploy to production**

34. Go back to the GitLab tab. In the left sidebar, select **Code** > **Tags**, then **New tag**.
35. In **Tag name**, type `v1.2.0`. Leave **Create from** as `main`. In **Message**, type `Release 1.2.0`.
36. Select **Create tag**.
37. In the left sidebar, select **Build** > **Pipelines**. Select the status badge of the top row, the tag `v1.2.0`.
38. Wait until the pipeline shows `Blocked`. On the `deploy_production` job, select **Run** (▶).
39. When `deploy_production` has passed, open `http://192.168.56.10:8082` in a browser tab. Production shows `Versi 1.2.0`.
40. In GitLab, in the left sidebar, select **Deploy** > **Releases**. `v1.2.0` is at the top.

    ![Releases list with v1.2.0 at the top](img/day3/05-01-release-v1-2-0.png)

### 5.2 — The disaster

1. In SSH:
   ```bash
   sudo /opt/lab/fault.sh disaster
   ```
   It takes about 5 minutes and prints nothing until it ends with `Disaster applied. Check the project in GitLab.`
2. As `aminah`, refresh the project. GitLab shows `404: Page not found` and `Make sure the address is correct and the page has not moved.` The project, its merge requests, tags and releases are gone.

### 5.3 — Recover from the backup

1. Restore from the backup `latihan` took in Topic 3.4, exactly as on Day 2 Topic 9:
   ```bash
   sudo gitlab-ctl stop puma
   sudo gitlab-ctl stop sidekiq
   sudo gitlab-ctl status
   sudo gitlab-backup restore BACKUP=<the name from Topic 3.4, without _gitlab_backup.tar>
   sudo gitlab-ctl reconfigure
   sudo gitlab-ctl restart
   ```
   The restore asks `Do you want to continue (yes/no)?` twice: type `yes` each time. On the lab VM the restore took about 8 minutes and ended with `Restore task is done.`; `reconfigure` took about 2 minutes.

   > **`timeout: run: postgresql` after the restart?** PostgreSQL did not stop in time, so it simply kept running. No harm: run `sudo gitlab-ctl status` and check that every line starts with `run:`.
2. Wait about 5 minutes until GitLab loads again (`502` until then). As `aminah`, open the project and select **Deploy** > **Releases**. `v1.1.0` is at the top again.

   ![Releases list after the restore, without v1.2.0](img/day3/05-02-release-missing.png)

### 5.4 — What the backup could not save

The project is back, but `v1.2.0` is not: no release, no tag, no merge request. The backup was taken in Topic 3, and everything after it is lost.

That gap is the RPO. Discuss in your group:
- How much work does your team do in a day? Could you afford to lose it?
- A nightly backup loses up to a day. Is that acceptable for your GitLab?
- What else did you lose? (Production at port 8082 still runs `1.2.0`: the server's files were not part of the disaster, but GitLab no longer knows about that deploy.)

To finish, re-create the release: repeat 5.1 from step 1 to step 40. It goes faster the second time: on the lab VM the whole release took about 7 minutes. Look at the merge request number: it has the same number as the merge request that was lost (`!12` on the lab VM), because GitLab's counters came back from the backup too. **Deploy** > **Releases** lists `v1.2.0`, `v1.1.0` and `v1.0.2` again.

**Checkpoint ✅** The project is back from the backup, you can say why `v1.2.0` was missing, and `v1.2.0` is released again.

---

## Topic 6 — Wrap-up: your maintenance routine (concept)

**Goal:** leave with a routine you can use on your own GitLab.

| When | What |
|---|---|
| Every day | Backup runs (cron), and the file is copied off the server. Services are up. |
| Every week | The check list from Topic 3.5. |
| Before an upgrade | Upgrade path, background migrations finished, disk space, backup + `backup-etc`, broadcast message, snapshot if it is a VM. |
| After an upgrade | Version check, background migrations finished, a pipeline runs, runners updated, a **new** backup. |

> **On a real server, also:** HTTPS with a real certificate, outgoing email (so users get notifications and password resets), backups stored on another machine, and monitoring that warns you before the disk fills.

---

## End of Day 3 — what you should have

- An upgrade plan for 19.4.11 → 19.5.9: the path, the checks, and the steps in order.
- Two runners, `runner-lab-1` and `runner-lab-2`, both online.
- A weekly check list, and five faults found and fixed.
- `v1.2.0` released, lost in a disaster, and released again after a restore.

**Security recap**
- A runner token is a secret: treat it like a password.
- Backups restore only into the same version: back up straight after every upgrade.
- A backup that stays on the server is lost with the server.

**End of the course: shut the VM down.** In your SSH session:
```bash
sudo poweroff
```
