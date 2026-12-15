# Day 1 — Administration & Release Workflow Basics (WELCOME JDN)

> **Today you run GitLab as its administrator, and then as a release team:** you look inside the server, change its configuration safely, set up users and permissions, and ship the first two versions of `sistem-aduan` through merge requests and tags.
> **Do this before the course:** install VirtualBox and import the lab VM (next section). The download is large, so do it at home or in the office, not on the morning of Day 1.

## Before the course — install VirtualBox and import the lab VM

**Goal:** have the lab server `gitlab-lab` in VirtualBox on your laptop, switched off and ready for Topic 1.

**Waiting time:** the 8.3 GB download, then 5–15 minutes for the import. Do this at home.

**You need:** Windows 10 or 11, about 30 GB of free disk space (the 8.3 GB download and the imported VM), and the Google Drive link your trainer sent.

### Install VirtualBox

1. Download Oracle VirtualBox 7.1 for Windows hosts from `https://www.virtualbox.org`.
2. Run the installer and keep every default. When Windows asks to install the network drivers, select **Install**: the lab VM needs them.
3. When the installer finishes, start **Oracle VirtualBox**. The `VirtualBox Manager` window opens.

### Check VirtualBox's private network

Your laptop talks to the lab VM on a private network that only the two of them share. VirtualBox makes it during the install.

1. In the VirtualBox Manager, select **File** > **Tools** > **Network Manager**.
2. Select the **Host-only Networks** tab.
3. You should see `VirtualBox Host-Only Ethernet Adapter` with the address `192.168.56.1/24`.
4. If the list is empty, select **Create**. A new adapter appears with `192.168.56.1/24`.

### Download and check the lab VM

1. Open the Google Drive link your trainer sent. Download `gitlab-lab-19.4.ova` (8.3 GB) and `SHA256SUMS.txt`. Put both in your `Downloads` folder.
   > **Google Drive says it cannot scan the file for viruses?** That is normal for a file this big. Select **Download anyway**.
2. Open **PowerShell** and check the download is complete:
   ```powershell
   cd $HOME\Downloads
   Get-FileHash .\gitlab-lab-19.4.ova -Algorithm SHA256
   ```
   It takes a minute or two. The long code under `Hash` must match the one next to `gitlab-lab-19.4.ova` in `SHA256SUMS.txt`. If it does not, the download is broken: download it again.

### Import the VM

1. In the VirtualBox Manager, select **File** > **Import Appliance**.
2. Next to **File**, select the folder icon, choose `gitlab-lab-19.4.ova`, and select **Open**. Select **Next**.
3. VirtualBox shows the appliance settings: name `gitlab-lab`, 4 CPUs, 6144 MB of RAM. Keep them.
4. Leave **MAC Address Policy** as it is. The VM finds its network by name, not by MAC address.
5. Select **Finish**. The import takes 5–15 minutes.
6. When it is done, `gitlab-lab` appears in the list, `Powered Off`.

### Check the VM's network setting

1. Select **gitlab-lab**, then **Settings** > **Network**.
2. Select the **Adapter 2** tab. It shows `Attached to: Host-only Adapter` and `Name: VirtualBox Host-Only Ethernet Adapter`.
3. Select **OK**.

> **`Name` is empty?** Select the **Name** list and choose **VirtualBox Host-Only Ethernet Adapter**, then select **OK**.

> **Do not start the VM yet.** You take a snapshot first, in Topic 1. Keep the `.ova` until the course is over, in case you need to import again.

**Checkpoint ✅** The VirtualBox Manager lists `gitlab-lab` as `Powered Off`, and the Network Manager shows `192.168.56.1/24`.

## Before you start

> **How to read these notes**
> - **Bold** = something you click, select or press: select **Save changes**, press **Enter**.
> - `Grey` = something you look for on the screen, or type exactly: the page shows `Update password`, type `aminah`.

- [ ] VirtualBox is installed and the VM `gitlab-lab` appears in the VirtualBox Manager.
- [ ] Your laptop is plugged in, and sleep is turned off while the course runs (Windows **Settings** > **System** > **Power & battery** > **Screen, sleep & hibernate timeouts** → **When plugged in, put my device to sleep after: Never**). If the laptop sleeps while the VM runs, the VM can freeze.
- [ ] A web browser (Chrome, Edge or Firefox).

Lab sign-in details (they exist only inside the lab VM):

| Where | Username | Password |
|---|---|---|
| Ubuntu (SSH) | `latihan` | `Latihan@2026` |
| GitLab administrator | `root` | `Latihan@JDN2026` |
| GitLab lab users (you create them in Topic 6) | `aminah`, `farid`, `siti`, `kumar` | first `pass1234`, then `JDN@Lab26` |

---

## Topic 1 — Environment setup

**Goal:** start the lab server, sign in to GitLab in the browser and to Ubuntu over SSH (Secure Shell), and confirm which GitLab version you are running.

**Waiting time:** 10–15 minutes while GitLab starts (error `502` is normal), plus about 3 minutes for the full version report. Read Topic 2 while you wait.

**Open:** the VirtualBox Manager, a web browser and PowerShell.

### 1.1 — Take the start-of-day snapshot

A snapshot is a saved copy of the whole VM. If a lab goes wrong, you go back to it in a minute.

1. In the VirtualBox Manager, select the **gitlab-lab** VM. It must show `Powered Off`.
2. Next to the VM name, select the menu icon, then **Snapshots**.
3. Select **Take**.
4. In **Snapshot Name**, type `Hari1-Mula`.
5. Select **OK**.

> **Snapshot first, with the VM switched off.** Take every snapshot in this course while the VM is powered off. A snapshot of a running VM may not resume cleanly.

### 1.2 — Start the VM

1. Select **gitlab-lab**.
2. Select the small arrow next to **Start**, then **Headless Start**. The VM runs in the background without a window.
3. Wait. Ubuntu starts in about a minute, but GitLab needs 10–15 minutes to be ready on a laptop.

> **Error "Waiting for GitLab to boot" (HTTP 502)?** This is normal while GitLab starts. The page reloads by itself every 5 seconds. Use the time for Topic 2.

### 1.3 — Sign in to GitLab as the administrator

1. In the browser, open `http://192.168.56.10`.

   Every participant uses this same address. Each VM runs on its own laptop, on a private network between that laptop and its VM only, so the addresses never clash.

   > **Page does not open at all** ("This site can't be reached" or a timeout, not the 502 page)? Find out where it breaks:
   >
   > 1. **The laptop side.** In PowerShell, type `ipconfig`. Look for an adapter with this line:
   >    ```text
   >    IPv4 Address. . . . . . . . . . . : 192.168.56.1
   >    ```
   >    Windows may call that adapter `VirtualBox Host-Only Network` or just `Ethernet 2`. If no adapter shows `192.168.56.1`, VirtualBox's network is missing: call the trainer.
   > 2. **The VM side.** In the VirtualBox Manager, select **gitlab-lab** > **Show**. A console window opens. Sign in as `latihan` with `Latihan@2026`, then type:
   >    ```bash
   >    ip -4 -brief addr
   >    ```
   >    ```text
   >    lo               UNKNOWN        127.0.0.1/8
   >    enp0s3           UP             10.0.2.15/24
   >    enp0s8           UP             192.168.56.10/24
   >    ```
   >    `enp0s8` with `192.168.56.10` is the address you open in the browser. (`enp0s3` is VirtualBox's internet connection for the VM; you do not use it.) Close the console window and choose **Continue running in the background**.
   > 3. **Between them.** In PowerShell:
   >    ```powershell
   >    ping 192.168.56.10
   >    ```
   >    `Reply from 192.168.56.10` → the network is fine; GitLab is still starting, wait a few minutes. `Request timed out` → disconnect any VPN and try again. Still timing out: call the trainer.

2. In **Username or primary email**, type `root`.
3. In **Password**, type `Latihan@JDN2026`.
4. Select **Sign in**.

   ![GitLab sign-in page](img/day1/01-03-sign-in.png)

5. The first time, GitLab shows `Create your first project`. Select **Skip**: you create the project properly in Topic 6.

   ![Create your first project page with the Skip button](img/day1/01-04-first-project-skip.png)

6. GitLab then shows `Set up your profile`. Select **Skip** again.

   ![Set up your profile page with the Skip button](img/day1/01-04-profile-skip.png)

### 1.4 — Sign in to Ubuntu over SSH

1. Open **PowerShell** on your laptop.
2. Type:
   ```powershell
   ssh latihan@192.168.56.10
   ```
3. The first time, SSH asks whether to trust the server. Type `yes` and press **Enter**.
4. Type the password `Latihan@2026` (nothing appears while you type) and press **Enter**.

You now see a prompt like `latihan@gitlab-lab:~$`. Every `bash` command in this course is typed here.

### 1.5 — Check the GitLab version

1. The quick way, from the package manager:
   ```bash
   dpkg -s gitlab-ce | grep '^Version'
   ```
   ```text
   Version: 19.4.11-ce.0
   ```
2. The full report. It takes about 3 minutes on a laptop, so start it and wait:
   ```bash
   sudo gitlab-rake gitlab:env:info
   ```
   Part of the output:
   ```text
   GitLab information
   Version:	19.4.11
   Revision:	11d82574346
   Directory:	/opt/gitlab/embedded/service/gitlab-rails
   DB Adapter:	PostgreSQL
   DB Version:	17.12
   URL:		http://192.168.56.10
   ```
3. In the browser, in the upper-right corner, select **Admin**. On the `Dashboard` page, the `Components` box shows `GitLab v19.4.11`.

   ![Admin area dashboard with the Components box](img/day1/01-05-admin-dashboard-version.png)

> **Recap:** `19.4.11` is deliberately not the newest GitLab. Everyone stays on this version for the whole course, so the steps and pictures match.

**Checkpoint ✅** You are signed in to GitLab as `root`, you have an SSH prompt on `gitlab-lab`, and both show version 19.4.11.

---

## Topic 2 — Release management concepts (concept)

**Goal:** agree on the words the rest of the course uses.

| Word | Meaning in this course |
|---|---|
| Release | A version of the application that users get, for example `1.0.1`. |
| Version | The number of a release, written `MAJOR.MINOR.PATCH` (Topic 10). |
| Tag | A fixed name in Git that marks the exact code of a release, for example `v1.0.1`. |
| Environment | Where a release runs: staging (for testing) and production (for real users). |
| Merge request (MR) | A request to bring changes from one branch into another, with review before it is accepted. |
| Rollback | Going back to the previous good release when a new one causes problems. |

Who does what in a release team, mapped to the lab users you create today:

| Role | What they do | Lab user | GitLab role |
|---|---|---|---|
| Developer | Writes changes on a branch, opens merge requests | `farid`, `siti` | Developer |
| Reviewer / Maintainer | Reviews changes and accepts them into `main` | `aminah` | Maintainer |
| Release manager | Decides what goes out, creates version tags, deploys to production | `aminah` | Maintainer |
| QA / auditor | Reads code, issues and history, changes nothing | `kumar` | Reporter |
| System administrator | Keeps the GitLab server running, backs it up, upgrades it | you, as `root` and `latihan` | Administrator |

The course flow, using one application, `sistem-aduan` (a complaint portal for a unit in JDN):

**Day 1:** users and permissions → branch → merge request → review → merge → tag `v1.0.0`, hotfix `v1.0.1`
**Day 2:** pipeline → staging → production → release → rollback → database → backup → restore
**Day 3:** everyday Git with VS Code and Fork → runners → routine checks → troubleshooting → final release and disaster recovery

**Checkpoint ✅** You can say who in your own team would play `aminah`, `farid` and `kumar`.

---

## Topic 3 — Inside GitLab

**Goal:** know which services make up GitLab and where it keeps its configuration, data and logs, so you know where to look when something breaks.

**Open:** your SSH session.

### 3.1 — The services

1. Type:
   ```bash
   sudo gitlab-ctl status
   ```
   ```text
   run: gitaly: (pid 4288) 1000s; run: log: (pid 790) 2643s
   run: gitlab-workhorse: (pid 4302) 1000s; run: log: (pid 791) 2643s
   run: logrotate: (pid 4314) 999s; run: log: (pid 786) 2643s
   run: nginx: (pid 4326) 999s; run: log: (pid 785) 2643s
   run: postgresql: (pid 4337) 998s; run: log: (pid 794) 2643s
   run: puma: (pid 4349) 995s; run: log: (pid 787) 2643s
   run: redis: (pid 4363) 993s; run: log: (pid 799) 2642s
   run: sidekiq: (pid 4388) 987s; run: log: (pid 797) 2643s
   ```
   `run:` means the service is up; the number after it is how many seconds it has been running. `down:` would mean it has stopped.

| Service | What it does, in one line |
|---|---|
| `nginx` | The front door: receives every browser and Git request on port 80. |
| `gitlab-workhorse` | Handles heavy requests (Git pushes, file uploads) so Puma does not have to. |
| `puma` | The GitLab web application itself (Ruby on Rails). Stopped Puma = error 502. |
| `sidekiq` | Runs background jobs: sending notifications, updating permissions, cleaning up. |
| `gitaly` | Stores and reads the Git repositories. |
| `postgresql` | The database: users, projects, merge requests, settings (Day 2). |
| `redis` | Fast temporary storage: sessions, caches and the job queue for Sidekiq. |
| `logrotate` | Keeps log files from filling the disk. |

> **Later, in production:** a full server also runs monitoring services (Prometheus and exporters). They are switched off in this lab VM to save memory.

### 3.2 — Where things live

| Folder | What is in it |
|---|---|
| `/etc/gitlab` | Configuration: `gitlab.rb` (your settings) and `gitlab-secrets.json` (encryption keys) |
| `/var/opt/gitlab` | Data: repositories, the PostgreSQL database, backups |
| `/var/log/gitlab` | Logs, one folder per service |

1. List the configuration folder:
   ```bash
   sudo ls /etc/gitlab
   ```
   ```text
   gitlab.rb  gitlab-secrets.json  trusted-certs
   ```
   Both files can only be read by `root`. That is why every command here starts with `sudo`.
2. See how much space the data uses:
   ```bash
   sudo du -sh /var/opt/gitlab/* | sort -rh | head -5
   ```
   ```text
   492M	/var/opt/gitlab/postgresql
   131M	/var/opt/gitlab/gitaly
   10M	/var/opt/gitlab/prometheus
   412K	/var/opt/gitlab/redis
   288K	/var/opt/gitlab/git-data
   ```
3. List the log folders:
   ```bash
   sudo ls /var/log/gitlab
   ```

> **Never** share or lose `gitlab-secrets.json`. Without it, a restored backup cannot read its encrypted data (Day 2).

**Checkpoint ✅** You can name the folder that holds the configuration, the one that holds the data, and the service that stops when GitLab shows error 502.

---

## Topic 4 — Server configuration

**Goal:** change a GitLab setting the safe way: back up the file, edit it, apply it, check it, and recover from a typing mistake.

**Waiting time:** about 15 minutes in total: `reconfigure` takes about 5 minutes, and GitLab shows `502` for about 5 minutes after the restart.

**Open:** your SSH session, and the browser signed in as `root`.

### 4.1 — Back up the configuration file

1. Before any change, copy the file:
   ```bash
   sudo cp /etc/gitlab/gitlab.rb /etc/gitlab/gitlab.rb.bak
   ```

### 4.2 — Read the lab settings

1. Open the file:
   ```bash
   sudo nano /etc/gitlab/gitlab.rb
   ```
2. Near the top, find the line `external_url 'http://192.168.56.10'`. This is the address GitLab gives itself.
3. Press **Ctrl+W**, type `--- LAB` (three dashes, a space, then `LAB`) and press **Enter**. nano jumps to the lab settings at the end of the file, around line 3816:
   ```ruby
   # --- LAB: settings changed in the course ---
   # Day 1 Topic 4 changes this time zone.
   gitlab_rails['time_zone'] = 'UTC'

   # --- LAB: low-memory settings ---
   # From GitLab's guide "Running GitLab in a memory-constrained environment".
   # They let GitLab run in a small VM. A real server with enough memory does not need them.

   # Puma (web server): single process instead of several workers.
   puma['worker_processes'] = 0

   # Sidekiq (background jobs): fewer threads.
   sidekiq['concurrency'] = 10
   ```
   Scroll down to read the rest of the block. Almost every other line in `gitlab.rb` starts with `#`: it is a comment showing a default you could change.

### 4.3 — Change the time zone

First look at the time GitLab shows now, so you can compare it afterwards.

1. In the browser, in the upper-right corner, select **Admin**.
2. In the left sidebar, select **Instance overview** > **Users**.
3. Select **Administrator** (`root`).
4. Find `Current sign-in at`. It shows when you signed in this morning, for example `Dec 14, 2026 1:05am`. Compare it with your laptop clock: GitLab is 8 hours behind, because the server runs on UTC. Write the time down.
5. Back in nano, go to the line `gitlab_rails['time_zone'] = 'UTC'` (two lines below `--- LAB: settings changed in the course ---`).
6. Change `UTC` to `Asia/Kuala_Lumpur`. The line becomes:
   ```ruby
   gitlab_rails['time_zone'] = 'Asia/Kuala_Lumpur'
   ```
7. Press **Ctrl+O**, then **Enter** to save. Press **Ctrl+X** to leave nano.

### 4.4 — Apply and check

1. Apply the configuration. This takes about 5 minutes on a laptop:
   ```bash
   sudo gitlab-ctl reconfigure
   ```
   It ends with lines like:
   ```text
   Infra Phase complete, 11/686 resources updated in 05 minutes 18 seconds
   gitlab Reconfigured!
   ```
2. Check that GitLab wrote the new value into the application's own settings file:
   ```bash
   sudo grep time_zone /var/opt/gitlab/gitlab-rails/etc/gitlab.yml
   ```
   ```text
       time_zone: "Asia/Kuala_Lumpur"
   ```
3. Check that every service still runs:
   ```bash
   sudo gitlab-ctl status
   ```
4. In the browser, refresh the `Administrator` page: press **F5**.

   > **Error `502`?** GitLab is still restarting. Wait a minute and press **F5** again.

5. Look at `Current sign-in at` again. It is the same sign-in, but now shown 8 hours later, for example `Dec 14, 2026 9:05am`, and it matches your laptop clock.

| Command | When to use it |
|---|---|
| `sudo gitlab-ctl reconfigure` | After every change to `gitlab.rb`. Writes the settings out and restarts what needs it. |
| `sudo gitlab-ctl status` | To see which services run. |
| `sudo gitlab-ctl restart` | To restart everything (GitLab shows 502 for a few minutes). |
| `sudo gitlab-ctl restart puma` | To restart one service. |

**Break it on purpose**

1. Open the file again:
   ```bash
   sudo nano /etc/gitlab/gitlab.rb
   ```
2. Press **Ctrl+W**, type `--- LAB` and press **Enter**. The time zone line is two lines below.
3. Delete the closing quote at the end, so the line reads `gitlab_rails['time_zone'] = 'Asia/Kuala_Lumpur`.
4. Save (**Ctrl+O**, **Enter**) and leave (**Ctrl+X**).
5. Run reconfigure:
   ```bash
   sudo gitlab-ctl reconfigure
   ```
   After about 30 seconds it stops with:
   ```text
   Recipe Compile Error in /opt/gitlab/embedded/cookbooks/cache/cookbooks/gitlab-base/recipes/default.rb
   SyntaxError
   /etc/gitlab/gitlab.rb:3821: syntax error, unexpected local variable or method, expecting end-of-input
   ```
   `gitlab.rb` is Ruby code. A missing quote makes the rest of the file part of one long text, so Ruby notices the mistake a few lines after it (line 3821), not on the line you broke. Look at the reported line and the lines above it. GitLab did not apply anything; it still runs with the old settings.

**Put everything back**

1. Open the file, find the time zone line, add the closing quote back:
   ```ruby
   gitlab_rails['time_zone'] = 'Asia/Kuala_Lumpur'
   ```
2. Save, leave and run reconfigure again:
   ```bash
   sudo gitlab-ctl reconfigure
   ```
   It ends with `gitlab Reconfigured!`.
3. Restart GitLab so every service runs with the new settings:
   ```bash
   sudo gitlab-ctl restart
   ```
   The browser shows `502` for about 5 minutes while Puma starts. Wait until the sign-in page or your dashboard comes back.

> **If you cannot find your mistake:** put the copy back with `sudo cp /etc/gitlab/gitlab.rb.bak /etc/gitlab/gitlab.rb` and run reconfigure. This is why you always copy the file first.

**Checkpoint ✅** `Current sign-in at` for `root` matches your laptop clock, `sudo grep time_zone /var/opt/gitlab/gitlab-rails/etc/gitlab.yml` shows `Asia/Kuala_Lumpur`, reconfigure ends with `gitlab Reconfigured!`, and GitLab opens in the browser again.

---

## Topic 5 — Admin area tour

**Goal:** know the administrator pages you will use in this course, and lock down two settings every government GitLab needs.

**Open:** GitLab in the browser, signed in as `root`.

### 5.1 — Dashboard

1. In the upper-right corner, select **Admin**.
2. In the left sidebar, select **Instance overview** > **Dashboard**. You see counts of projects, users and groups, and the `Components` box with the versions of GitLab and its parts.
3. At the top you may see yellow banners, such as `Check the restrictions for new users` or `Web IDE single origin fallback is enabled`. They are reminders, not errors. You deal with the first one in 5.2; select **Acknowledge** on it afterwards. Ignore the Web IDE one: this course does not use the Web IDE.

### 5.2 — Turn off self sign-up

Anyone who can open the sign-in page can create an account until you turn this off.

1. In the left sidebar, select **Settings** > **General**.
2. Expand **New user account restrictions**.
3. Clear the **Allow new user accounts** checkbox. (`Require admin approval for new user accounts` below it is already ticked; leave it.)

   ![New user account restrictions with Allow new user accounts cleared](img/day1/05-03-new-user-account-restrictions.png)

4. Select **Save changes**.

### 5.3 — Check that new projects are private by default

1. On the same page, expand **Visibility and access controls**.
2. Under `Default project visibility`, `Private` is already selected: GitLab 19 chooses it by default. Leave it.

### 5.4 — System information and background migrations

1. In the left sidebar, select **Monitoring** > **System information**. You see CPU, memory and disk use of the server.

   ![System information page](img/day1/05-06-system-information.png)

2. In the left sidebar, select **Monitoring** > **Background migrations**. It lists database jobs that run after an upgrade.

**Try it**
1. Sign out (your avatar in the upper-right corner > **Sign out**). The sign-in page no longer has a `Register now` link.
2. Sign in again as `root`.

**Checkpoint ✅** The sign-in page has no register link, and `Default project visibility` is `Private`.

---

## Topic 6 — Users, groups and projects

**Goal:** create the release team, the `jdn` group with its `aplikasi` subgroup, and the `sistem-aduan` project, then push the starter code into it.

**Open:** GitLab as `root`; your SSH session.

### 6.0 — How to structure groups and projects (concept)

GitLab has three building blocks:

- **Project:** one Git repository, with its own merge requests, pipelines and releases. As a rule, one project = one thing you build and release.
- **Group:** a folder for projects and people. Members of a group get the same role in everything inside it.
- **Subgroup:** a group inside a group. Use it to split a large organisation into divisions, products or teams.

**Best practice**

- Add people at the highest group that fits their job, not project by project. Their role flows down to every subgroup and project below.
- Keep the tree shallow: 2–3 levels is enough. Deep trees make long URLs and confuse people.
- Use short, lowercase paths without spaces (`sistem-aduan`, not `Sistem Aduan Baru`). The path becomes the URL and the `git clone` address, so do not rename it later.
- Keep shared things (CI templates, common scripts, base images) in their own project or subgroup, so every team uses the same copy.
- Set visibility to Private unless there is a reason to open it up.

**Example 1 — Small team (1–3 developers, 1–2 applications)**

One group is enough. Everyone is a member of the group.

```text
unit-ict/                      group    ← add the 3 developers here
├── portal-unit                project
└── skrip-backup               project
```

**Example 2 — Department (4–10 developers, several systems)**

One group for the department, one subgroup per area of work.

```text
bahagian-ict/                  group    ← head of section: Owner
├── aplikasi/                  subgroup ← developers: Developer
│   ├── sistem-aduan           project
│   └── sistem-cuti            project
├── infra/                     subgroup ← system administrators: Maintainer
│   └── skrip-pelayan          project
└── shared/                    subgroup ← everyone: Reporter (read)
    └── ci-templates           project
```

**Example 3 — Large organisation (more than 10 developers, several teams, vendors)**

The top group is the whole organisation. Below it, one subgroup per division, then one per product team. Vendors get their own subgroup so their access stays inside it.

```text
agensi/                              top group  ← only a few Owners (IT management)
├── bahagian-digital/                division
│   ├── portal-rakyat/               product    ← team A (8 developers)
│   │   ├── frontend                 project
│   │   ├── backend-api              project
│   │   └── mobile-app               project
│   └── sistem-hr/                   product    ← team B (5 developers)
│       ├── hr-web                   project
│       └── hr-integrasi             project
├── platform/                        DevOps team ← Maintainer here, Reporter for others
│   ├── ci-templates                 project
│   └── docker-images                project
└── vendor-abc/                      vendor     ← vendor staff added here only
    └── modul-pembayaran             project
```

How access flows in Example 3:

| Person | Added to | Can see |
|---|---|---|
| Team A developer | `agensi/bahagian-digital/portal-rakyat` as Developer | Only the three `portal-rakyat` projects |
| Release manager of the division | `agensi/bahagian-digital` as Maintainer | Every project in the division |
| Vendor developer | `agensi/vendor-abc` as Developer | Only `modul-pembayaran` |
| IT director | `agensi` as Owner | Everything |

**Our lab setup**

The lab is a small version of Example 2: one group, one subgroup, one project.

```text
jdn/                           group (Private) ← aminah, farid, siti, kumar added here
└── aplikasi/                  subgroup
    └── sistem-aduan           project → http://192.168.56.10/jdn/aplikasi/sistem-aduan
```

The team is added once, to `jdn`, and their roles flow down to `aplikasi` and `sistem-aduan`.

**Checkpoint ✅** You can sketch the group tree for your own team and say at which level each person would be added.

### 6.1 — Create the four users

The lab has no email server, so you set each password yourself.

1. In the upper-right corner, select **Admin**.
2. In the left sidebar, select **Instance overview** > **Users**.
3. Select **New user**.
4. Fill in the **Account** section for `aminah`:

   | Field | Value |
   |---|---|
   | **Name** | `Aminah` |
   | **Username** | `aminah` |
   | **Email** | `aminah@jdn.lab` |

   ![New user form](img/day1/06-04-new-user-form.png)

5. Leave `Access level` as `Regular`. Select **Create user**.
6. On the user's page, select **Edit**.
7. In **Password**, type `pass1234`. In **Password confirmation**, type it again.
8. Select **Save changes**.
9. Repeat steps 2–8 for the other three users:

   | Name | Username | Email |
   |---|---|---|
   | `Farid` | `farid` | `farid@jdn.lab` |
   | `Siti` | `siti` | `siti@jdn.lab` |
   | `Kumar` | `kumar` | `kumar@jdn.lab` |

> **Why a temporary password?** When an administrator sets a password, GitLab makes the user choose a new one at their first sign-in. The administrator never knows the password the user really uses. That is how it should work on your real server too.

### 6.2 — Each user sets their own password

Use a private (incognito) window to act as another user, so `root` stays signed in in your normal window. In Chrome or Edge press **Ctrl+Shift+N**; in Firefox **Ctrl+Shift+P**.

1. Open a private window and go to `http://192.168.56.10`.
2. Sign in as `aminah` with `pass1234`.
3. GitLab opens the `Update password` page. Fill in:

   | Field | Value |
   |---|---|
   | **Current password** | `pass1234` |
   | **New password** | `JDN@Lab26` |
   | **Confirm password** | `JDN@Lab26` |

   ![Update password page at first sign-in](img/day1/06-12-update-password.png)

4. Select **Update password**. GitLab asks you to sign in again: sign in as `aminah` with `JDN@Lab26`.
5. Close the private window.
6. Repeat steps 1–5 for `farid`, `siti` and `kumar`.

From now on every lab user signs in with `JDN@Lab26`.

### 6.3 — Create the group `jdn`

A group holds projects and members together, like a department.

1. In your normal window (as `root`), in the top bar, just right of the `Search or go to…` box, select **Create new** (**+**) > **New group**. This works while you are still in the Admin area; GitLab leaves the Admin area by itself when it opens the new group.
2. Select **Create group**.
3. Fill in:

   | Field | Value |
   |---|---|
   | **Group name** | `jdn` |
   | `Group URL` | `jdn` (filled in for you) |
   | **Visibility level** | **Private** |

   ![Create group form](img/day1/06-17-create-group.png)

4. Select **Create group**.

### 6.4 — Create the subgroup `aplikasi`

You need the `jdn` group page: its left sidebar is headed `Group`. If the left sidebar is headed `Admin area` (for example the breadcrumb shows `Admin area / Groups / jdn`), there is no `Create subgroup` button. Leave the Admin area first:

> ⚠️ **Get out of the Admin area to the `jdn` group page**
>
> 1. In the upper-left corner, select the **GitLab logo**. The left sidebar changes to `Your work`.
> 2. In the left sidebar, select **Groups**.
> 3. In the list, select **jdn**. The `jdn` group page opens: the left sidebar is headed `Group`.
>
> ![Your work > Groups: select jdn](img/day1/06-18-your-work-groups.png)

Already on the `jdn` group page (left sidebar headed `Group`)? Start at step 4.

4. In the upper-right of the page, to the left of the dark `Create project` button, select **Create subgroup**. (The same button also appears in the middle of the empty page.)

   ![The jdn group page with the Create subgroup button](img/day1/06-19-create-subgroup-button.png)

5. In **Subgroup name**, type `aplikasi`. `Subgroup URL` already shows `jdn`, and `Private` is already selected.

   ![Create subgroup form](img/day1/06-20-create-subgroup-form.png)

6. At the bottom, select **Create subgroup**.

### 6.5 — Add the team to the group

Members of `jdn` get the same role in everything inside it, including `aplikasi` and its projects. Add them now, before the push in 6.7: a user who is not a member cannot see the project, so Git answers "repository not found".

1. Go back to the `jdn` group (select **jdn** in the breadcrumb at the top).
2. In the left sidebar, select **Manage** > **Members**.
3. Select **Invite members**.
4. In **Email addresses or GitLab usernames**, type `aminah` and select her from the list.
5. In **Role** (it shows `Guest`), select **Maintainer**.
6. Leave `Grant temporary access` empty. Select **Invite**.

   ![Invite members dialog](img/day1/06-25-invite-members.png)

7. Repeat steps 3–6 for the others:

   | User | Role |
   |---|---|
   | `farid` | **Developer** |
   | `siti` | **Developer** |
   | `kumar` | **Reporter** |

> **Later, in production:** use **Grant temporary access** (an end date) for contractors and temporary staff, so their access ends by itself.

### 6.6 — Create the project `sistem-aduan`

1. Open the `aplikasi` subgroup (**jdn** > **aplikasi**).
2. Select **Create project**.
3. Select **Create blank project**.
4. Fill in:

   | Field | Value |
   |---|---|
   | **Project name** | `sistem-aduan` |
   | `Project URL` | `jdn/aplikasi` (already selected) |
   | **Project slug** | `sistem-aduan` |
   | **Visibility Level** | **Private** |

5. Clear the **Initialize repository with a README** checkbox. The project must be empty, or the push in 6.7 is refused.

   ![Create blank project form with README cleared](img/day1/06-34-create-blank-project.png)

6. Select **Create project**.

### 6.7 — Push the starter code as `aminah`

The starter code is already on the VM in `/home/latihan/sistem-aduan`, as a Git repository with one commit.

1. In your SSH session, go to the folder and look at it:
   ```bash
   cd ~/sistem-aduan
   ls
   git log --oneline
   ```
   ```text
   app.js  CHANGELOG.md  index.html  README.md  scripts  style.css  tests  VERSION
   c83603f Keluaran pertama Sistem Aduan 1.0.0
   ```
2. Tell Git where the project is on the server:
   ```bash
   git remote add origin http://192.168.56.10/jdn/aplikasi/sistem-aduan.git
   ```
3. Push the branch `main`:
   ```bash
   git push -u origin main
   ```
4. Git asks for `Username`: type `aminah`. For `Password`: type `JDN@Lab26`.
   ```text
   To http://192.168.56.10/jdn/aplikasi/sistem-aduan.git
    * [new branch]      main -> main
   branch 'main' set up to track 'origin/main'.
   ```
5. In the browser, open the project (**jdn** > **aplikasi** > **sistem-aduan**). You see the files.

   ![Project page after the push](img/day1/06-39-project-files.png)

> **Error "HTTP Basic: Access denied" even though the password is right?** `aminah` has not yet changed her own password (6.2). This also happens when `root` typed `JDN@Lab26` for her in the Admin area: GitLab treats any password set by an administrator as temporary, and Git refuses a temporary password. Fix:
> 1. Open a private window, go to `http://192.168.56.10` and sign in as `aminah` with the password you gave her.
> 2. GitLab opens the `Update password` page. Current password: the one you just used. New password and Confirm password: `JDN@Lab26`. Select **Update password**.
> 3. Close the private window and run `git push -u origin main` again.

> **Error "repository not found"?** `aminah` is not yet a member of `jdn` (6.5), or the membership was added a few seconds ago. Check 6.5 and push again.

**Checkpoint ✅** The project `jdn/aplikasi/sistem-aduan` shows the files `index.html`, `VERSION` and `CHANGELOG.md`, and the commit "Keluaran pertama Sistem Aduan 1.0.0".

---

## Topic 7 — Roles, permissions, protected branches and tags

**Goal:** make sure only the release manager can change `main` and create release tags, and prove it.

**Open:** GitLab as `root`, and a private window for `farid`.

### 7.1 — The roles you use

| Can… | Reporter (`kumar`) | Developer (`farid`, `siti`) | Maintainer (`aminah`) |
|---|---|---|---|
| Read code, issues, merge requests | ✅ | ✅ | ✅ |
| Create a branch and push to it | — | ✅ | ✅ |
| Open a merge request | — | ✅ | ✅ |
| Merge into a protected branch | — | only if allowed | ✅ |
| Create a protected tag (`v*`) | — | only if allowed | ✅ |
| Change project settings | — | — | ✅ |

Owner sits above Maintainer and can also delete the project. `root`, as administrator, can do everything.

### 7.2 — Protect `main`

1. Open the project **sistem-aduan**.
2. In the left sidebar, select **Settings** > **Repository**.
3. Expand **Branch rules**. `main` is already listed: GitLab protects the default branch.
4. The list has two rows. Use the second row, the one that starts with `main` and has the labels `default` and `protected`. On that row, at the right, select **View details**.

   ![Branch rules list: use View details on the second row, main](img/day1/07-05-branch-rules-list.png)

   You are on the right page when `Rule target` shows `main` and the page has `Allowed to merge` and `Allowed to push and merge` boxes.

   > **Page shows `All branches` and no "Allowed to…" boxes?** You opened the first row. Select your browser's **Back** button and use **View details** on the `main` row.

5. Check `Allowed to merge`: it already shows `Maintainers`. Leave it.
6. Under `Allowed to push and merge`, select **Edit**. In the panel that opens on the right, tick **No one**, then select **Save changes**.

   ![Branch rule details for main](img/day1/07-06-branch-rule-main.png)

Now nobody pushes straight into `main`, not even `aminah`. Every change arrives through a merge request, and only a Maintainer can accept it.

### 7.3 — Protect release tags `v*`

A tag is a fixed name on one commit. `v1.0.0` means "this exact code is release 1.0.0". A branch moves forward with every new commit, but a tag never moves. Whoever can create a `v…` tag decides what counts as a release, so you protect it.

**What the version number means.** A version is `MAJOR.MINOR.PATCH`, and the tag is `v` plus that number, for example `v1.4.2`:

| Part | Increase when… | Example in `sistem-aduan` | Version |
|---|---|---|---|
| MAJOR | Users or other systems must change something to keep working | Every user must now log in; old complaint links stop working | `1.4.2` → `2.0.0` |
| MINOR | Something new is added, and nothing old breaks | A new page to check complaint status | `1.4.2` → `1.5.0` |
| PATCH | Only fixes, nothing new | The spelling of the page title is corrected | `1.4.2` → `1.4.3` |

When you increase a part, every part to its right goes back to `0`. Topic 10.1 has the full rules and who decides the number.

1. Go back to **Settings** > **Repository**.
2. Expand **Protected tags**.
3. Select **Add tag**.
4. Select **Select tag or create wildcard**, type `v*`, then select **Create wildcard v\***.
5. Select the **Allowed to create** dropdown and choose **Maintainers**. Choose it yourself: do not rely on what the dropdown shows before you open it.

   ![Protect a tag form with v* and Maintainers](img/day1/07-12-protected-tag-form.png)

6. Select **Protect**.

   ![Protected tags with v* for Maintainers](img/day1/07-12-protected-tag.png)

Every tag that starts with `v` (`v1.0.0`, `v1.0.1`…) can now only be created by a Maintainer.

### 7.4 — Prove it as `farid`

1. Open a private window and sign in as `farid` (`JDN@Lab26`).
2. Open **jdn** > **aplikasi** > **sistem-aduan** and select **index.html**.
3. Select **Edit** > **Edit single file**.
4. Change any word, then select **Commit changes**.
5. Look at the commit dialog. It says `You don't have permission to commit to main`: GitLab offers only a `New branch` (with a name already filled in) and ticks `Create a merge request for this change`.

   ![Commit dialog for farid offering only a new branch](img/day1/07-17-farid-new-branch-only.png)

6. Select **Cancel** and leave the page without saving.

> **Selected Commit changes by mistake?** No harm done: `main` is untouched. GitLab saved your change on a new branch, for example `farid-main-patch-32793`, and the project page now shows "You pushed to farid-main-patch-…". Remove that branch so it does not get in the way in Topic 9:
> 1. In the left sidebar, select **Code** > **Branches**.
> 2. Find the `farid-main-patch-…` row. At its far right, after the `New` button and the download button, there are three vertical dots (**⋮**). Select them, then **Delete branch**. Use the dots on that row, not the ones at the top of the page beside `New branch`.
>
>    ![Branches page: the three dots on the farid branch row open Delete branch](img/day1/07-18-delete-branch-menu.png)
>
> 3. GitLab warns the branch "hasn't been merged into main". That is expected. Select **Yes, delete branch**.
>
> If a `New merge request` page opened and you submitted it, close that merge request first: open it and select **Close merge request**.

**Checkpoint ✅** `main` shows `Allowed to merge: Maintainers` and `Allowed to push and merge: No one`; `v*` is protected for Maintainers; `farid` is offered a new branch only.

---

## Topic 8 — Branching strategy (concept)

**Goal:** a simple, shared way of working with branches that keeps `main` always ready to release.

This course uses GitLab Flow, a light version:

1. `main` always holds code that can be released.
2. Each change happens on a short-lived branch created from `main`.
3. The branch comes back into `main` through a merge request, after review.
4. A release is a tag on `main` (`v1.0.0`).
5. An urgent fix for something already released is a hotfix branch, handled the same way, and gets a new patch tag (`v1.0.1`).

Branch names say what the branch is for:

| Prefix | Use | Example |
|---|---|---|
| `feature/` | New function | `feature/nombor-telefon` |
| `hotfix/` | Urgent fix for a released version | `hotfix/tajuk-salah` |

> **Later, in production:** agree the branch prefixes in your team and write them in the project's `README.md`. Branch rules can protect patterns such as `release/*` too.

**Checkpoint ✅** You can explain why nobody pushes straight into `main` in this project.

---

## Topic 9 — Merge requests: review and approval

**Goal:** take one change from a developer's idea to `main`: branch, merge request, review comment, fix, approval and merge.

**Open:** a private window as `farid`, and your normal window as `aminah` (sign out `root` and sign in as `aminah`).

### 9.1 — `farid` makes the change on a new branch

The complaint form needs a phone number field.

1. As `farid`, open the project and select **index.html**.
2. Select **Edit** > **Edit single file**.

> **Copy and paste the code lines** in this course rather than typing them: the editor closes HTML tags for you as you type, so typed lines end up with an extra `</label>`.
3. Find these two lines:
   ```html
         <label for="emel">E-mel</label>
         <input type="email" id="emel" name="emel" required>
   ```
4. After them, add an empty line and these two lines:
   ```html
         <label for="telefon">Nombor telefon</label>
         <input type="tel" id="telefon" name="telefon">
   ```
5. Select **Commit changes**.
6. In **Commit message**, type `Tambah medan nombor telefon`.
7. Under **New branch**, replace the suggested name with `feature/nombor-telefon`.
8. Make sure **Create a merge request for this change** is ticked.

   ![Commit dialog with new branch and merge request ticked](img/day1/09-08-commit-new-branch.png)

9. Select **Commit changes**. GitLab opens the `New merge request` form.
10. In `Title`, leave `Tambah medan nombor telefon`.
11. In **Description**, type `Tambah medan nombor telefon pada borang aduan.`
12. Select the **Reviewer** dropdown (it shows `Unassigned`). In **Request review from**, type `aminah` and select **Aminah**. Select anywhere outside the list to close it.
13. Leave `Delete source branch when merge request is accepted` ticked. Select **Create merge request**.

    ![New merge request form with reviewer aminah](img/day1/09-13-new-merge-request.png)

> **Why is "Delete source branch" ticked already?** A feature branch is temporary: it exists only to carry one change into `main`. After the merge, every commit from it is in `main`, so the branch has nothing left to do. Deleting it keeps the branch list short, so everyone can see what is still being worked on. Nothing is lost: the merge request keeps the full history of the branch. GitLab ticks it for every new project. The setting is in **Settings** > **Merge requests** > **Merge options** > **Enable "Delete source branch" option by default**. Untick it only for a branch that must live on after the merge.

### 9.2 — `aminah` reviews

1. As `aminah`, in the left sidebar select **Code** > **Merge requests**, then open **Tambah medan nombor telefon**.
2. Select the **Changes** tab. Added lines are green.
3. Hover over the line `<input type="tel" id="telefon" name="telefon">` and select the comment icon that appears on the left.
4. Type: `@farid Sila tambah contoh format nombor, contohnya 012-3456789.` When you type `@far`, a list of users opens: select **Farid**, then type the rest.
5. Select **Add comment now**.

   ![Review comment on line 24 that mentions @farid](img/day1/09-18-review-comment.png)

> **Why `@farid`?** Writing `@` plus a username mentions that person. GitLab puts the comment on their `To-Do List`, so they know someone is waiting for them. Without the mention, `farid` gets no to-do. He can still spot it in **Code** > **Merge requests**: the merge request row shows a speech-bubble badge `0 of 1`, meaning one thread is waiting and none is resolved yet. On a server with email, he would also get an email.
>
> **Already posted the comment without `@farid`?** Under Aminah's comment, select **Reply…**, type `@farid`, select **Farid**, then select **Reply**. That creates the to-do for 9.3.

### 9.3 — `farid` fixes it

1. As `farid`, look at the top bar: the **To-do items** icon (a tick in a box) now shows `1`. Select it. The `To-Do List` shows that Aminah mentioned you in `Tambah medan nombor telefon`. Select the item: it opens the merge request at Aminah's comment. Read it.
2. Open the project. In the branch selector above the files (it shows `main`), choose **feature/nombor-telefon**.
3. Select **index.html** > **Edit** > **Edit single file**.
4. Change the line to:
   ```html
         <input type="tel" id="telefon" name="telefon" placeholder="012-3456789">
   ```
5. Select **Commit changes**. In **Commit message**, type `Tambah contoh format nombor telefon`.
6. Keep `Commit to the current feature/nombor-telefon branch`. Select **Commit changes**.
7. In the left sidebar, select **Code** > **Merge requests**, then **Tambah medan nombor telefon**.
8. Select the **Overview** tab and scroll to the bottom. There is no `Merge` button for `farid`, only the message `Ready to merge by members who can write to the target branch.`

   ![Merge request seen by farid, without a Merge button](img/day1/09-25-farid-no-merge-button.png)

This is the protection from Topic 7 working: a developer cannot accept their own change into `main`. (`farid` may see an `Approve` button. Approval is optional in this edition, so it does not let him merge.)

### 9.4 — `aminah` approves and merges

1. As `aminah`, refresh the merge request. In the comment thread, reply `OK, terima kasih.` and select **Resolve thread**.
2. Select **Approve**.
3. Select **Merge**.

   ![Merge request merged](img/day1/09-29-merged.png)

4. Open **index.html** on `main` and check that the phone field with `placeholder="012-3456789"` is there.
5. Because `Delete source branch` was ticked (9.1 step 13), GitLab deleted `feature/nombor-telefon` during the merge. Check in **Code** > **Branches**: only `main` is left. If the merged box says `Did not delete the source branch` instead, the box was unticked: select **Delete source branch** there.

> **On Premium:** you can make approvals required (for example "2 approvals before merge"). In GitLab Community Edition (CE), `Approve` is a recorded sign-off but does not block anything. The real control in CE is who is allowed to merge (Topic 7). That is why `aminah`, the Maintainer, is the only one who can merge.

**Checkpoint ✅** The merge request shows `Merged`, the review comment is resolved, and `main` contains the phone field.

---

## Topic 10 — Versioning and tags

**Goal:** mark a release with a protected version tag, and see that only the release manager can create one.

### 10.1 — Semantic versioning

A version is `MAJOR.MINOR.PATCH`. Each part answers one question about what changed since the last release. Look back at the table in 7.3 for what each part means.

**The rules**
1. When you increase a part, every part to its right goes back to `0`: `1.4.2` → `1.5.0` (not `1.5.2`), `1.4.2` → `2.0.0`.
2. The parts are whole numbers, not decimals: after `1.9.0` comes `1.10.0`, not `2.0.0`.
3. A released version never changes. If `1.4.3` has a bug, the fix is `1.4.4`. You never move or reuse the tag `v1.4.3`.
4. `0.x.y` means "still being built, anything may change". `1.0.0` is the first version for real users.
5. A test build before a release can carry a suffix: `2.0.0-rc.1` ("release candidate 1") comes before `2.0.0`.

**The tag name** is `v` plus the version: `v1.4.3`. The `v` is the usual habit in GitLab and most projects, and your protected tag rule `v*` (7.3) matches it. Write tags the same way every time.

**Who decides the number:** the release manager (`aminah`). Read what was merged since the last tag, then ask, in this order:
- Must anyone change something to keep working? → MAJOR
- If not: is anything new? → MINOR
- If not: PATCH

> **Examples you already use.** GitLab `19.4.11` follows this pattern: a major release once a year, a minor every month, a patch for fixes. Ubuntu `24.04` uses a different scheme, numbered by date: year 2024, month 04. Either works, as long as the whole team follows one scheme.

`sistem-aduan` keeps its version in two files:
- `VERSION` holds just the number, for example `1.0.0`. The pipeline reads it on Day 2.
- `CHANGELOG.md` lists, newest first, what changed in each version, in words users understand.

### 10.2 — `aminah` creates `v1.0.0`

1. As `aminah`, in the left sidebar select **Code** > **Tags**.
2. Select **New tag**.
3. Fill in:

   | Field | Value |
   |---|---|
   | **Tag name** | `v1.0.0` |
   | **Create from** | `main` |
   | **Message** | `Keluaran pertama Sistem Aduan` |

   ![New tag form for v1.0.0](img/day1/10-04-new-tag.png)

4. Select **Create tag**.

### 10.3 — `farid` tries

1. As `farid`, select **Code** > **Tags** > **New tag**.
2. In **Tag name**, type `v1.0.9`. **Create from**: `main`. Select **Create tag**.
3. GitLab refuses: `You are not allowed to create this tag as it is protected.`

   ![Error when farid creates a protected tag](img/day1/10-08-protected-tag-error.png)

4. Now type `uji-1` as **Tag name** and select **Create tag**. This works: `uji-1` does not match `v*`.
5. Go back to **Code** > **Tags**. Next to `uji-1`, select **Delete tag** (the bin icon). In `Permanently delete tag?`, select **Yes, delete tag**.

**Checkpoint ✅** **Code** > **Tags** lists `v1.0.0` only; `farid` could not create `v1.0.9`.

---

## Topic 11 — Hands-on lab: a hotfix release

**Goal:** do a full patch release on your own, using what you did in Topics 9 and 10. The steps are shorter now; look back if you need to.

**The story:** Siti notices that the page title says `Sistem Adaun`. It should be `Sistem Aduan`. The fix must go out as version `1.0.1`.

### Your tasks

1. **`siti` reports the bug.** As `siti`, in the left sidebar select **Plan** > **Work items** > **New item**. The form is called `New issue`; leave `Type` as `Issue`. Title: `Tajuk halaman salah eja: Sistem Adaun`. Select **Create issue**. Note its number (`#1`).
2. **`farid` fixes it on a hotfix branch.** As `farid`, edit `index.html` and change both `Sistem Adaun` to `Sistem Aduan` (in `<title>` and in `<h1>`). In the commit dialog, set **New branch** to `hotfix/tajuk-salah` and clear **Create a merge request for this change**: the merge request comes after the version update.
3. **`farid` updates the version, on the same branch.** In the branch selector, switch to **hotfix/tajuk-salah**:
   - Edit `VERSION` so it contains only `1.0.1`. Commit to the current branch.
   - Edit `CHANGELOG.md` and add this section above `## [1.0.0]`, then commit to the current branch:
     ```markdown
     ## [1.0.1] - Pembetulan tajuk

     - Betulkan ejaan tajuk: "Adaun" kepada "Aduan".

     ```
4. **`farid` opens the merge request.** **Code** > **Merge requests** > **New merge request**, source branch `hotfix/tajuk-salah`, target `main`. Title `Betulkan ejaan tajuk`. In **Description** type `Closes #1`. Reviewer `aminah`.
5. **`aminah` reviews and merges.** Check the **Changes** tab shows three files: `index.html`, `VERSION`, `CHANGELOG.md`. **Approve**, then **Merge**.
6. **`aminah` tags the release.** **Code** > **Tags** > **New tag**: `v1.0.1` from `main`, message `Pembetulan tajuk`.
7. **`kumar` checks, but cannot change.** As `kumar`, open **Code** > **Branches**. There is no `New branch` button: a Reporter can read but not create branches.

> **Why are VERSION and CHANGELOG in the same merge request?** Because nobody can push straight into `main`, not even `aminah`. The version number travels with the fix it describes and is reviewed with it.

**Checkpoint ✅** Issue `#1` is `Closed` (the merge request closed it with `Closes #1`), the page title on `main` says "Sistem Aduan", `VERSION` is `1.0.1`, and **Code** > **Tags** lists `v1.0.0` and `v1.0.1`.

---

## End of Day 1 — what you should have

- GitLab 19.4.11 running, time zone `Asia/Kuala_Lumpur`, self sign-up off, new projects private by default.
- Users `aminah` (Maintainer), `farid` and `siti` (Developers), `kumar` (Reporter) in the group `jdn`, all signing in with `JDN@Lab26`.
- Project `jdn/aplikasi/sistem-aduan` with `main` protected (merge: Maintainers, push: No one) and tags `v*` protected (create: Maintainers).
- Two merged merge requests, issue `#1` closed, tags `v1.0.0` and `v1.0.1`.

**Security recap**
- Self sign-up off and private by default are the first two settings on any new GitLab server.
- An administrator sets a temporary password; the user chooses the real one. Nobody else should know it.
- Protecting `main` and `v*` turns "please don't push to main" from a rule people must remember into something GitLab enforces.
- The passwords in these notes exist only inside the lab VM. Never reuse them on a real system.

**Extra, if you finish early**
- As `siti`, try to merge the next merge request someone opens. What does she see?
- As `root`, go to **Admin** > **Instance overview** > **Users**, open **kumar** and look at the **Groups and projects** tab: where does his access come from?

**End of the day: shut the VM down.** In your SSH session:
```bash
sudo poweroff
```
Wait until the VirtualBox Manager shows `Powered Off` before you close the laptop.

**Tomorrow (Day 2):** a pipeline builds and tests `sistem-aduan` on every change, deploys it to staging and production, and you roll a bad release back.

---

## Command cheat-sheet

| Command | What it does |
|---|---|
| `ssh latihan@192.168.56.10` | Sign in to the lab server |
| `dpkg -s gitlab-ce \| grep '^Version'` | GitLab version, quickly |
| `sudo gitlab-rake gitlab:env:info` | Full version and environment report (slow) |
| `sudo gitlab-ctl status` | Which GitLab services run |
| `sudo cp /etc/gitlab/gitlab.rb /etc/gitlab/gitlab.rb.bak` | Back up the configuration before a change |
| `sudo nano /etc/gitlab/gitlab.rb` | Edit the configuration |
| `sudo gitlab-ctl reconfigure` | Apply the configuration |
| `sudo gitlab-ctl restart` | Restart all services (502 for a few minutes) |
| `git remote add origin <url>` | Connect a local repository to a GitLab project |
| `git push -u origin main` | Send the branch `main` to GitLab |
| `sudo poweroff` | Shut the VM down cleanly |
