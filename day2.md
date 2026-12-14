# Day 2 — CI/CD Releases, then Maintenance Begins

> **Today you make the server do the work, then you learn to protect it:** you fix three everyday Git problems, build a pipeline that tests, builds and deploys `sistem-aduan` to staging and production, roll a bad release back, and in the afternoon you look inside the database, take a backup and restore from it.
> **Carry-over from Day 1:** GitLab 19.4.11 is running; users `aminah` (Maintainer), `farid`, `siti` (Developers), `kumar` (Reporter) are in the `jdn` group; project `jdn/aplikasi/sistem-aduan` has `main` protected (merge: Maintainers, push: No one) and tags `v*` protected; tags `v1.0.0` and `v1.0.1` exist; everyone signs in with `JDN@Lab26`.

## Before you start

> **How to read these notes**
> - **Bold** = something you click, select or press: select **Save changes**, press **Enter**.
> - `Grey` = something you look for on the screen, or type exactly: the page shows `Pipeline`, type `aminah`.

- [ ] The VM `gitlab-lab` is powered off in the VirtualBox Manager (you shut it down at the end of Day 1).
- [ ] Your laptop is plugged in and will not sleep while the course runs.
- [ ] A web browser, and PowerShell for the SSH (Secure Shell) sessions in the afternoon.

New words in today's notes:

| Word | Meaning |
|---|---|
| CI/CD | Continuous Integration / Continuous Delivery: GitLab runs your tests and your deploy steps automatically on every change. |
| Pipeline | The set of jobs GitLab runs for one change, grouped into stages that run in order. |
| Job | One command list that a runner carries out, for example "run the tests" or "copy the build to staging". |
| Stage | A group of jobs that run together; the next stage starts only when the one before it passes. |
| Runner | The program that actually runs the jobs. This VM already has one, `runner-lab-1`. |
| Artifact | A file a job produces and passes on, for example the packaged build. |
| Environment | A place a release runs: `staging` (testing) on port 8081, `production` (real users) on port 8082. |
| YAML | The plain-text format of the pipeline file `.gitlab-ci.yml`. Spaces at the start of a line matter. |
| Merge conflict | Two branches changed the same line; a person must choose which version to keep. |
| Rebase | Replay a branch's commits on top of the newest `main`, so the branch is up to date. |
| Revert | A new commit that undoes an earlier one, without deleting history. |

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

> **Missed Day 1, or your VM is broken?** Your trainer has a ready-made VM in the state the end of Day 1 leaves it in: `gitlab-lab-hari2.ova`, on the same Google Drive link.
> 1. In the VirtualBox Manager, right-click your old **gitlab-lab** (if you have one), then **Remove** > **Delete all files**. Two VMs with the same name, or the same address, cannot work side by side.
> 2. Download `gitlab-lab-hari2.ova` (8.3 GB) and `SHA256SUMS.txt`, then check and import it exactly as in Day 1, "Before the course" (same settings: 4 CPUs, 6144 MB, Adapter 2 = Host-only Adapter).
> 3. Carry on below with the snapshot. Everything from Day 1 is already there: the users, the project, merge requests `!1` and `!2`, tags `v1.0.0` and `v1.0.1`.

### Take the start-of-day snapshot

A snapshot is a saved copy of the whole VM. If a lab goes wrong today, you go back to it in a minute.

1. In the VirtualBox Manager, select the **gitlab-lab** VM. It must show `Powered Off`.
2. Next to the VM name, select the menu icon, then **Snapshots**.
3. Select **Take**.
4. In **Snapshot Name**, type `Hari2-Mula`.
5. Select **OK**.

> **Snapshot first, with the VM switched off.** A snapshot of a running VM may not resume cleanly.

### Start the VM and sign in

1. Select **gitlab-lab**, then the arrow next to **Start** > **Headless Start**.
2. Wait 10–15 minutes. GitLab shows `Waiting for GitLab to boot` (error `502`) until it is ready; that is normal.
3. In the browser, open `http://192.168.56.10`.
4. In **Username or primary email**, type `aminah`.
5. In **Password**, type `JDN@Lab26`.
6. Select **Sign in**.

**Checkpoint ✅** The VM shows `Running`, and you are signed in as `aminah`.

---

## Topic 1 — Three everyday Git problems

**Goal:** meet three problems every team hits, and fix each one in GitLab: a branch that has fallen behind `main`, two changes to the same line, and a merge you need to undo.

**Open:** GitLab as `aminah` in your normal window. In 1.1 and 1.3 `aminah` works alone: she makes each change on a branch and merges her own merge request (MR). In 1.2, `farid` and `siti` each make one change in a private window, and `aminah` merges.

> **Nobody can commit straight to `main`** (Day 1, Topic 7). So every change today goes on a new branch, with an MR, and the MR brings it into `main`. The steps below spell this out every time.

> **Copy and paste the code lines** rather than typing them: the editor adds closing tags and brackets as you type.

### 1.1 — A branch that has fallen behind `main`

`aminah` is about to make a branch and leave it open. While it waits, another MR goes into `main`. Her branch has not seen that change, so anything tested on it was tested against old code.

**First change: `style.css`, on the branch `practice/behind` (leave its MR open)**

1. In the browser, open `http://192.168.56.10/jdn/aplikasi/sistem-aduan`. The file list shows `main` in the branch selector above the files.
2. In the file list, select **style.css**.
3. Select **Edit** > **Edit single file**. The editor opens.
4. Click just before the first character of line 1 (`body {`). Press **Enter** to push it down one line, then press the **Up arrow** key to go to the new empty line 1.
5. Paste this line:
   ```css
   /* Sistem Aduan styles */
   ```
6. Below the editor, select **Commit changes**. The commit dialog opens.
7. In **Commit message**, type `Add comment to style.css`.
8. Under **New branch**, replace the suggested name with `practice/behind`.
9. Make sure **Create a merge request for this change** is ticked.
10. Select **Commit changes**. GitLab opens the `New merge request` form.
11. On the form, leave `Assignee` and `Reviewer` empty (they show `Unassigned`): today `aminah` works alone, so nobody else is asked to review. Select **Create merge request**. The MR page opens.
12. The MR page now shows a **Merge** button. Do not select it yet: this MR must stay open while another change goes into `main`. You come back to it in step 25.

**Second change: `app.js`, on the branch `practice/other` (merge it straight away)**

13. In the left sidebar, select **Code** > **Repository**. The branch selector shows `main`.
14. In the file list, select **app.js**.
15. Select **Edit** > **Edit single file**.
16. Click just before the first character of line 1. Press **Enter**, then press the **Up arrow** key.
17. Paste this line:
    ```javascript
    // Sistem Aduan script
    ```
18. Select **Commit changes**.
19. In **Commit message**, type `Add comment to app.js`.
20. Under **New branch**, replace the suggested name with `practice/other`.
21. Make sure **Create a merge request for this change** is ticked, and select **Commit changes**.
22. On the `New merge request` form, leave `Assignee` and `Reviewer` empty (they show `Unassigned`), then select **Create merge request**.
23. On the MR page, select **Merge**. If the page still says GitLab is checking the MR, wait a few seconds, refresh the page (press **F5**), then select **Merge**. Do not go on until the page shows `Merged`: `main` now has the `app.js` change.

**Back to the first MR**

24. In the left sidebar, select **Code** > **Merge requests**. The `Open` tab lists one MR, `Add comment to style.css`.

    > **Two MRs listed, `Add comment to app.js` too?** It was not merged in step 23. Select it, select **Merge**, wait for `Merged`, then come back here. Without that merge, `main` has not moved, and the next step shows nothing.

25. Select **Add comment to style.css**.
26. Find the `Ready to merge!` box. In the small text just above the **Merge** button, GitLab says `The source branch is 2 commits behind the target branch`: the `app.js` commit, plus the merge commit GitLab added when `aminah` merged `practice/other`.

    ![The MR showing its branch is behind main](img/day2/01-01-branch-behind.png)

27. At the end of that same line, select the blue link **Rebase source branch**. It is a link, not a button.
28. In the dialog, select **Rebase**. GitLab says `Scheduled a rebase of branch practice/behind`: it replays `aminah`'s commit on top of the newest `main`.
29. Wait a few seconds, then refresh the page (press **F5**). The `commits behind` line is gone.
30. Select **Merge**. If the button says **Set to auto-merge** instead, refresh the page again first.

> **Rebase or merge `main` in?** Both bring a branch up to date. Rebase keeps the history in a straight line and is safe on a branch only one person uses. Never rebase a branch other people are also working on.

### 1.2 — A merge conflict

On a real team, two people change the same line in two different branches. GitLab merges the first one, but not the second: it cannot guess which version of the line the team wants. Here `farid` makes change A and `siti` makes change B, both starting from the same `main`. Then `aminah` merges them.

> **One private window at a time.** All private windows of a browser share one sign-in. So `farid` closes his private window before `siti` opens hers. Your normal window stays signed in as `aminah` the whole time.

**Change A: `farid`, on the branch `practice/title-a`**

1. Open a private window: in Chrome or Edge press **Ctrl+Shift+N**; in Firefox press **Ctrl+Shift+P**.
2. In the private window, go to `http://192.168.56.10`.
3. In **Username or primary email**, type `farid`. In **Password**, type `JDN@Lab26`. Select **Sign in**.
4. Go to `http://192.168.56.10/jdn/aplikasi/sistem-aduan`. The branch selector shows `main`.
5. In the file list, select **index.html**.
6. Select **Edit** > **Edit single file**.
7. Find line 12:
   ```html
   <p class="subtitle">Jabatan Digital Negara (latihan)</p>
   ```
8. Select the text `(latihan)` on that line and replace it with `- Bahagian Aduan`, so the line reads:
   ```html
   <p class="subtitle">Jabatan Digital Negara - Bahagian Aduan</p>
   ```
9. Select **Commit changes**.
10. In **Commit message**, type `Change subtitle (A)`.
11. Under **New branch**, replace the suggested name with `practice/title-a`.
12. Make sure **Create a merge request for this change** is ticked, and select **Commit changes**. GitLab opens the `New merge request` form.
13. Leave `Assignee` empty. Select the **Reviewer** dropdown (it shows `Unassigned`). In **Request review from**, type `aminah` and select **Aminah**. Select anywhere outside the list to close it.
14. Select **Create merge request**. The MR page has no **Merge** button for `farid`: only a Maintainer can merge into `main` (Day 1).
15. Close the private window. This signs `farid` out.

**Change B: `siti`, the same line, on the branch `practice/title-b`**

`main` still has the old line, because change A is not merged yet.

16. Open a new private window (**Ctrl+Shift+N**, or **Ctrl+Shift+P** in Firefox) and go to `http://192.168.56.10`.
17. In **Username or primary email**, type `siti`. In **Password**, type `JDN@Lab26`. Select **Sign in**.
18. Go to `http://192.168.56.10/jdn/aplikasi/sistem-aduan`. The branch selector shows `main`.
19. Select **index.html**, then **Edit** > **Edit single file**.
20. On line 12, replace `(latihan)` with `- Unit Pelanggan`, so the line reads:
    ```html
    <p class="subtitle">Jabatan Digital Negara - Unit Pelanggan</p>
    ```
21. Select **Commit changes**.
22. In **Commit message**, type `Change subtitle (B)`.
23. Under **New branch**, replace the suggested name with `practice/title-b`.
24. Make sure **Create a merge request for this change** is ticked, and select **Commit changes**.
25. On the `New merge request` form, leave `Assignee` empty. Select the **Reviewer** dropdown, type `aminah` in **Request review from**, and select **Aminah**. Select anywhere outside the list to close it.
26. Select **Create merge request**.
27. Close the private window. This signs `siti` out.

**`aminah` merges A, then tries B**

28. Go back to your normal window, where `aminah` is signed in. In the left sidebar, select **Code** > **Merge requests**. The `Open` tab lists `Change subtitle (A)` and `Change subtitle (B)`.
29. Select **Change subtitle (A)**, then **Merge**. Wait until the page shows `Merged`.
30. In the left sidebar, select **Code** > **Merge requests** again.
31. Select **Change subtitle (B)**. It shows `Merge blocked: 1 check failed`.
32. Select the arrow next to that message to expand it. It says `Merge conflicts must be resolved.`

    ![The MR blocked by a merge conflict](img/day2/01-02-conflict-blocked.png)

**Resolve the conflict**

On a real team, `siti` would usually resolve the conflict in her own MR. Here `aminah` does it, so nobody has to sign in again.

33. Select **Resolve conflicts**. The page takes a few seconds to load.
34. The page shows line 12 from both branches:
    - `our changes` is this branch, B (`siti`): `Unit Pelanggan`.
    - `their changes` is what is now on `main`, A (`farid`): `Bahagian Aduan`.
35. For this lab, keep B: select **Use ours**.

    ![Choosing Use ours on the Resolve conflicts page](img/day2/01-03-resolve-conflicts.png)

36. Select **Commit to source branch**. GitLab says `All merge conflicts were resolved. The merge request can now be merged.`
37. Refresh the page (press **F5**).
38. Select **Merge**.

> **The button says `Set to auto-merge`?** Straight after a rebase or a conflict fix, GitLab is still checking the MR. Refresh the page and the button changes back to **Merge**.

> **Why it happened:** both branches started from the same `main` and both changed one line. Whoever merges second must decide. Small branches that merge quickly have fewer conflicts.

### 1.3 — Undo a merge with Revert

A merged change turns out to be wrong. `aminah` does not delete history; she adds a new commit that does the opposite. GitLab writes that commit for her.

1. In the left sidebar, select **Code** > **Merge requests**.
2. Select the **Merged** tab.
3. Select **Change subtitle (B)**.
4. Find the box that starts `Merged by`. In it, select **Revert**. A dialog opens.
5. Check the dialog: **Revert in branch** shows `main`, and `Start a new merge request with these changes` is ticked. Leave both.

   ![The Revert dialog](img/day2/01-04-revert-dialog.png)

6. Select **Revert**. GitLab opens a `New merge request` form titled `Revert "Merge branch 'practice/title-b' into 'main'"`.
7. Leave `Assignee` and `Reviewer` empty (they show `Unassigned`), then select **Create merge request**.
8. On the MR page, select **Merge**.
9. In the left sidebar, select **Code** > **Repository**, then **index.html**. Line 12 is back to `Bahagian Aduan`, the version from before MR B.

> **Revert, do not rewrite.** A revert is a normal commit, so everyone's copy of `main` stays valid and the history still shows what happened.

**Checkpoint ✅** **Code** > **Merge requests** > **Merged** lists `Add comment to style.css` (rebased), `Change subtitle (A)` by `farid`, `Change subtitle (B)` by `siti` (conflict resolved) and its `Revert` MR.

---

## Topic 2 — CI/CD fundamentals

**Goal:** add a pipeline that tests and builds `sistem-aduan` on every change, and watch it run.

**Waiting time:** about 1–2 minutes for each pipeline run. From here on you wait for one in almost every topic.

**Open:** GitLab as `aminah`, on the project `http://192.168.56.10/jdn/aplikasi/sistem-aduan`.

Until now, every check was done by a person. A pipeline lets the server do it. `aminah` describes the work once, in a file named `.gitlab-ci.yml` at the top of the project, and GitLab runs it on every push. The jobs run on this VM's own runner, `runner-lab-1`, which was set up for you.

| Stage | Job | What it does | Added in |
|---|---|---|---|
| `test` | `test` | Runs `tests/check.sh`: the files exist, `VERSION` has the right shape, the form fields are there. | Topic 2 |
| `build` | `build` | Makes a `build/` folder and packs it into `sistem-aduan-<version>.tar.gz`. | Topic 2 |
| `deploy` | `deploy_staging` | Copies the build to the staging server. | Topic 3 |
| `deploy` | `deploy_production`, `release` | Copies a tagged version to production, and creates a GitLab release. | Topic 4 |

### 2.1 — See the runner

1. In the left sidebar, select **Settings** > **CI/CD**.
2. Next to **Runners**, select **Expand**.
3. The first tab, `Assigned project runners`, says `No project runners found`. Select the **Instance** tab: `runner-lab-1` is `Online` and `Idle`.

   ![The runner-lab-1 runner, online](img/day2/02-01-runner-online.png)

### 2.2 — Write the pipeline file on a branch

**Make the branch**

1. In the left sidebar, select **Code** > **Branches**.
2. Select **New branch**.
3. In **Branch name**, type `ci/pipeline`.
4. Leave **Create from** as `main`.
5. Select **Create branch**.

**Write the file**

6. In the left sidebar, select **Build** > **Pipeline editor**.
7. Look at the branch selector at the top of the page. It must show `ci/pipeline`. If it shows `main`, select it and choose **ci/pipeline**.
8. GitLab says `Get up and running with GitLab CI/CD`. On the `Write your own` card, select **Start building**. An editor opens with an example file.
9. Click inside the editor, press **Ctrl+A** to select all the example text, and press **Delete**.
10. Paste this in its place:

    ```yaml
    stages:
      - test
      - build

    test:
      stage: test
      script:
        - bash tests/check.sh

    build:
      stage: build
      script:
        - APP_VERSION=$(tr -d '[:space:]' < VERSION)
        - echo "Building version $APP_VERSION"
        - rm -rf build
        - mkdir build
        - cp index.html style.css app.js build/
        - echo "$APP_VERSION" > build/version.txt
        - tar -czf "sistem-aduan-$APP_VERSION.tar.gz" -C build .
      artifacts:
        paths:
          - build/
          - sistem-aduan-*.tar.gz
        expire_in: 1 week
    ```

    | Line | What it means |
    |---|---|
    | `stages:` | The order the work runs in: all of `test`, then all of `build`. |
    | `script:` | The commands the runner types, one per line. |
    | `APP_VERSION=$(...)` | Read the `VERSION` file, so `APP_VERSION` becomes `1.0.1`. |
    | `build/version.txt` | The page footer reads this file to show its version. |
    | `artifacts:` | Keep `build/` and the `.tar.gz` so later jobs, and you, can download them. |

11. Above the editor, GitLab shows `Pipeline syntax is correct.` Spaces at the start of a line matter in this file; if GitLab shows a red message instead, check the indentation against the block above.

    ![The Pipeline editor with valid syntax](img/day2/02-02-ci-valid.png)

**Commit it**

12. Scroll below the editor. In **Commit message**, type `Add CI pipeline: test and build`.
13. Check that **Branch** shows `ci/pipeline`.
14. Select **Commit changes**.

### 2.3 — Open the MR and merge it

1. In the left sidebar, select **Code** > **Merge requests**.
2. A banner says `You pushed to ci/pipeline`. In the banner, select **Create merge request**.
3. On the `New merge request` form, leave `Delete source branch when merge request is accepted` ticked.
4. Leave `Assignee` and `Reviewer` empty (they show `Unassigned`), then select **Create merge request**. The MR page opens.
5. The MR runs a pipeline on the branch first. Wait until it shows `Pipeline #… passed` (1–2 minutes).

   ![The MR with its branch pipeline passed](img/day2/02-03-mr-pipeline-passed.png)

6. Select **Merge**.

> **Keyboard shortcuts:** GitLab reacts to single keys when no text field is selected (for example `i` opens a new issue). Always click into a field before you type.

### 2.4 — Watch the pipeline on `main`

1. In the left sidebar, select **Build** > **Pipelines**. The top row is the newest run, on `main`.
2. Wait until that row shows `Passed`.
3. Select the row's status badge (`Passed`). You see two stages, `test` then `build`.

   ![The pipeline with its test and build stages](img/day2/02-04-pipeline-graph.png)

4. Select the **build** job. The log is the runner typing the commands from `aminah`'s file. Near the end:
   ```text
   Building version 1.0.1
   Uploading artifacts...
   build/: found 5 matching artifact files and directories
   sistem-aduan-*.tar.gz: found 1 matching artifact files and directories
   Job succeeded
   ```
5. On the right, under **Job artifacts**, select **Browse** to see the files the job kept.

   ![The build job log and its artifacts](img/day2/02-05-build-job-log.png)

**Checkpoint ✅** **Build** > **Pipelines** shows a passed pipeline on `main` with a `test` and a `build` job.

---

## Topic 3 — Variables and the staging deploy

**Goal:** store a secret safely as a CI/CD variable, then make every change on `main` deploy itself to the staging server.

**Open:** GitLab as `aminah`; a second browser tab for the staging site.

There are two web servers on this VM:

| Environment | Who it is for | Address | Deployed when |
|---|---|---|---|
| `staging` | the team, to test | `http://192.168.56.10:8081` | every change on `main`, automatically |
| `production` | real users | `http://192.168.56.10:8082` | a `v…` tag, started by hand (Topic 4) |

The script `scripts/deploy.sh`, already in the project, copies the build into `releases/<version>` on the server and points a `current` link at it.

### 3.1 — Add a masked variable

A pipeline often needs a token or password. It must never be written in `.gitlab-ci.yml`, because everyone who can read the project reads that file. `aminah` stores it as a CI/CD variable instead.

1. In the left sidebar, select **Settings** > **CI/CD**.
2. Next to **Variables**, select **Expand**.
3. Scroll to `Project variables` and select **Add variable**. A panel opens on the right.
4. Fill in (the token is fake; the lab sends nothing):

   | Field | Value |
   |---|---|
   | **Visibility** | leave **Masked** (the default) |
   | **Flags** | leave **Protect variable** ticked (the default) |
   | **Key** | `NOTIFY_TOKEN` |
   | **Value** | `glpat-LABLABLAB1234567890` |

   ![Adding the masked NOTIFY_TOKEN variable](img/day2/03-01-add-masked-variable.png)

5. Select **Add variable**. GitLab shows `Variable NOTIFY_TOKEN has been successfully added.`
6. Close the panel with **×**. The list shows `NOTIFY_TOKEN` with the labels `Protected` and `Masked`.

| Setting | What it does |
|---|---|
| Masked | GitLab replaces the value with `[MASKED]` in every job log. |
| Protect variable | Only pipelines on protected branches and tags get it: `main` and `v…` tags here. A pipeline on a feature branch does not. |

### 3.2 — Add the staging deploy job

**Make the branch**

1. In the left sidebar, select **Code** > **Branches**.
2. Select **New branch**.
3. In **Branch name**, type `ci/staging`. Leave **Create from** as `main`.
4. Select **Create branch**.

**Change the file**

5. In the left sidebar, select **Build** > **Pipeline editor**.
6. In the branch selector at the top, check it shows `ci/staging`. If not, select it and choose **ci/staging**. The file from Topic 2 is in the editor.
7. Click inside the editor, press **Ctrl+A**, and press **Delete**.
8. Paste the whole new file. It is the Topic 2 file with `deploy` added to `stages:` and a new job at the end:

   ```yaml
   stages:
     - test
     - build
     - deploy

   test:
     stage: test
     script:
       - bash tests/check.sh

   build:
     stage: build
     script:
       - APP_VERSION=$(tr -d '[:space:]' < VERSION)
       - echo "Building version $APP_VERSION"
       - rm -rf build
       - mkdir build
       - cp index.html style.css app.js build/
       - echo "$APP_VERSION" > build/version.txt
       - tar -czf "sistem-aduan-$APP_VERSION.tar.gz" -C build .
     artifacts:
       paths:
         - build/
         - sistem-aduan-*.tar.gz
       expire_in: 1 week

   deploy_staging:
     stage: deploy
     script:
       - APP_VERSION=$(tr -d '[:space:]' < VERSION)
       - echo "Sending notification (token $NOTIFY_TOKEN)"
       - bash scripts/deploy.sh staging "$APP_VERSION"
     environment:
       name: staging
       url: http://192.168.56.10:8081
     rules:
       - if: '$CI_COMMIT_BRANCH == "main"'
   ```

   | Line | What it means |
   |---|---|
   | `environment:` | Ties the job to `staging`, so GitLab records what is deployed there. |
   | `rules: if $CI_COMMIT_BRANCH == "main"` | Run this job only on `main`, never on a feature branch. |
   | `$NOTIFY_TOKEN` | The variable from 3.1. Watch what the log shows for it. |

9. Check that GitLab shows `Pipeline syntax is correct.` above the editor.

**Commit, open the MR, merge**

10. Below the editor, in **Commit message**, type `Add staging deploy`. Check that **Branch** shows `ci/staging`.
11. Select **Commit changes**.
12. In the left sidebar, select **Code** > **Merge requests**.
13. In the banner `You pushed to ci/staging`, select **Create merge request**.
14. On the form, leave `Assignee` and `Reviewer` empty (they show `Unassigned`), then select **Create merge request**.
15. Wait until the MR shows `Pipeline #… passed`.
16. Select **Merge**. If the button says **Set to auto-merge**, select it: GitLab merges when the pipeline passes.

### 3.3 — Watch staging deploy itself

1. In the left sidebar, select **Build** > **Pipelines**. The top row is the new pipeline on `main`. It has three stages.
2. Wait until it shows `Passed`, then select its status badge.
3. Select the **deploy_staging** job. In the log:
   ```text
   Sending notification (token [MASKED])
   Deploy versi 1.0.1 ke staging: /srv/sistem-aduan/staging/releases/1.0.1
   Siap. Buka http://192.168.56.10:8081
   ```
   The token never appears: that is the masked variable at work.

   ![The deploy_staging log with the token masked](img/day2/03-02-deploy-staging-log.png)

4. Open a new browser tab and go to `http://192.168.56.10:8081`. The complaint form appears with `Versi 1.0.1` at the bottom.

   ![The staging site showing version 1.0.1](img/day2/03-03-staging-site.png)

5. Go back to the GitLab tab. In the left sidebar, select **Operate** > **Environments**. `staging` is listed with its latest deployment and an **Open** button.

   ![The Environments page with staging](img/day2/03-04-environments.png)

**Checkpoint ✅** Port 8081 shows version `1.0.1`, the `deploy_staging` log shows `[MASKED]`, and **Operate** > **Environments** lists `staging`.

---

## Topic 4 — Production, releases and rollback

**Goal:** ship a new version to production from a tag, let the pipeline create the GitLab release, and learn where the rollback button is.

**Open:** GitLab as `aminah`.

The rule for production: only a `v…` tag deploys there, and a person must press the button. Only a Maintainer can create a `v…` tag (Day 1), so "who may release to production" is "who may tag".

> **On Premium:** *protected environments* can also limit who may press the production button. In Community Edition the protected tag does that job.

### 4.1 — Add the production and release jobs, and bump the version

`v1.0.1` was tagged on Day 1, before the pipeline existed, so it has no production deploy. So in this MR `aminah` also raises the version to `1.0.2`. It will be the first version the pipeline takes all the way to production.

**Make the branch**

1. In the left sidebar, select **Code** > **Branches**.
2. Select **New branch**.
3. In **Branch name**, type `ci/production`. Leave **Create from** as `main`.
4. Select **Create branch**.

**Add the two jobs**

5. In the left sidebar, select **Build** > **Pipeline editor**.
6. In the branch selector at the top, check it shows `ci/production`. If not, select it and choose **ci/production**.
7. Click inside the editor and press **Ctrl+End** to jump to the end of the file (after the `deploy_staging` job).
8. Press **Enter** twice to leave an empty line. The editor may indent the new line; press **Backspace** until the cursor is at the very left of the line.
9. Paste these two jobs. The `stages:` list at the top stays the same:

   ```yaml
   deploy_production:
     stage: deploy
     script:
       - APP_VERSION=$(tr -d '[:space:]' < VERSION)
       - bash scripts/deploy.sh production "$APP_VERSION"
     environment:
       name: production
       url: http://192.168.56.10:8082
     rules:
       - if: '$CI_COMMIT_TAG =~ /^v/'
         when: manual

   release:
     stage: deploy
     script:
       - echo "Preparing release for $CI_COMMIT_TAG"
     release:
       tag_name: '$CI_COMMIT_TAG'
       name: 'Sistem Aduan $CI_COMMIT_TAG'
       description: 'Release $CI_COMMIT_TAG of Sistem Aduan.'
     rules:
       - if: '$CI_COMMIT_TAG =~ /^v/'
   ```

   | Line | What it means |
   |---|---|
   | `rules: if $CI_COMMIT_TAG =~ /^v/` | These jobs appear only in a pipeline for a tag that starts with `v`. |
   | `when: manual` | `deploy_production` waits for a person to press **Run**. |
   | `release:` | Creates a GitLab release named after the tag. |

10. Check that GitLab shows `Pipeline syntax is correct.` If not, check that `deploy_production:` and `release:` start at the very left, like `deploy_staging:`.
11. In **Commit message**, type `Add production deploy and release`. Check that **Branch** shows `ci/production`.
12. Select **Commit changes**.

**Bump the version, on the same branch**

13. In the left sidebar, select **Code** > **Repository**.
14. Select the branch selector above the files (it shows `main`) and choose **ci/production**.
15. In the file list, select **VERSION**.
16. Select **Edit** > **Edit single file**.
17. Change `1.0.1` to `1.0.2`. The file holds only this one line.
18. Select **Commit changes**.
19. In **Commit message**, type `Bump version to 1.0.2`.
20. Keep `Commit to the current ci/production branch`. Select **Commit changes**.

**Open the MR and merge**

21. In the left sidebar, select **Code** > **Merge requests**.
22. In the banner `You pushed to ci/production`, select **Create merge request**.
23. On the form, leave `Assignee` and `Reviewer` empty (they show `Unassigned`), then select **Create merge request**.
24. If the pipeline is still running, the button reads **Set to auto-merge**: select it, and GitLab merges by itself when the pipeline passes. If the pipeline has already passed, select **Merge**.

    ![Set to auto-merge while the pipeline runs](img/day2/04-01-auto-merge.png)

25. In the left sidebar, select **Build** > **Pipelines**. Wait until the top row, on `main`, shows `Passed`.
26. In the staging tab, refresh `http://192.168.56.10:8081`. It shows `Versi 1.0.2`.

### 4.2 — Tag `v1.0.2` and deploy it to production

1. In the left sidebar, select **Code** > **Tags**.
2. Select **New tag**.
3. Fill in:

   | Field | Value |
   |---|---|
   | **Tag name** | `v1.0.2` |
   | **Create from** | `main` |
   | **Message** | `Release 1.0.2` |

4. Select **Create tag**. The tag starts a pipeline.
5. In the left sidebar, select **Build** > **Pipelines**. The top row shows the tag `v1.0.2`. Select its status badge.
6. `test`, `build` and `release` run by themselves, and `deploy_production` waits. When `release` has passed, refresh the page: the status changes from `Running` to `Blocked`.

   ![The tag pipeline waiting on deploy_production](img/day2/04-02-tag-pipeline-manual.png)

7. On the `deploy_production` job, select **Run** (▶).
8. Wait until `deploy_production` shows a green tick (`passed`).
9. Open a new browser tab and go to `http://192.168.56.10:8082`. Production shows `Versi 1.0.2`.

   ![The production site showing version 1.0.2](img/day2/04-03-production-site.png)

10. Go back to the GitLab tab. In the left sidebar, select **Deploy** > **Releases**. `Sistem Aduan v1.0.2` is there, made by the pipeline: no one filled in a form.

    ![The release created by the pipeline](img/day2/04-04-releases-list.png)

> **The `release` job is slow the first time.** Its log shows `A new version of glab is available` and pauses for about half a minute while the release tool checks for updates. That is normal.

### 4.3 — Where rollback lives

1. In the left sidebar, select **Operate** > **Environments**.
2. Select **production**.
3. The **Deployment history** tab lists every deploy, newest first.
4. The newest row has **Re-deploy to environment** (↻). Every older row has **Rollback environment** (↺): it runs that older deploy job again, so its version becomes `current` once more.

There is only one production deploy so far, so there is nothing to roll back to yet. `aminah` uses the button in the lab (Topic 5).

> **Why rollback is fast:** `scripts/deploy.sh` keeps every version under `releases/<version>` and only moves the `current` link. Rolling back moves the link back; nothing is rebuilt.

**Checkpoint ✅** Port 8082 shows `1.0.2`, **Deploy** > **Releases** lists `Sistem Aduan v1.0.2`, and **Operate** > **Environments** lists `staging` and `production`.

---

## Topic 5 — Hands-on lab: ship v1.1.0, then roll it back

**Goal:** take one feature all the way to production, then handle a bad release by rolling back. Every step uses something from Topics 1–4.

**Open:** GitLab as `aminah`; the staging and production sites in two more tabs.

**The story:** the team adds a `Tarikh aduan` (complaint date) field. It is a new feature, so the version goes to `1.1.0`. After it reaches production, a complaint comes in, and `aminah` puts `1.0.2` back.

### Part A — Ship v1.1.0

**The feature, on the branch `feature/complaint-date`**

1. In the left sidebar, select **Code** > **Repository**. The branch selector shows `main`.
2. Select **index.html**, then **Edit** > **Edit single file**.
3. Find the two phone-number lines from Day 1 (about lines 23–24):
   ```html
         <label for="telefon">Nombor telefon</label>
         <input type="tel" id="telefon" name="telefon" placeholder="012-3456789">
   ```
4. Click at the end of the second line, press **Enter**, and paste:
   ```html
         <label for="tarikh">Tarikh aduan</label>
         <input type="date" id="tarikh" name="tarikh">
   ```
5. Select **Commit changes**.
6. In **Commit message**, type `Add complaint date field`.
7. Under **New branch**, replace the suggested name with `feature/complaint-date`.
8. Make sure **Create a merge request for this change** is ticked, and select **Commit changes**.
9. On the `New merge request` form, leave `Assignee` and `Reviewer` empty (they show `Unassigned`), then select **Create merge request**. The MR page shows a **Merge** button: do not select it yet. The version change comes first (steps 10–15), and the MR is merged in step 19.

**The version, on the same branch**

10. In the left sidebar, select **Code** > **Repository**.
11. Select the branch selector (it shows `main`) and choose **feature/complaint-date**.
12. Select **VERSION**, then **Edit** > **Edit single file**.
13. Change `1.0.2` to `1.1.0`.
14. Select **Commit changes**. In **Commit message**, type `Bump version to 1.1.0`.
15. Keep `Commit to the current feature/complaint-date branch`. Select **Commit changes**.

**Merge**

16. In the left sidebar, select **Code** > **Merge requests**, then **Add complaint date field**.
17. Select the **Changes** tab. It shows two files: `index.html` and `VERSION`.
18. Select the **Overview** tab. Wait until it shows `Pipeline #… passed`.
19. Select **Merge**. If the button says **Set to auto-merge**, select it: GitLab merges when the pipeline passes.

**Check staging**

20. In the left sidebar, select **Build** > **Pipelines**. Wait until the top row, on `main`, shows `Passed`.
21. In the staging tab, refresh `http://192.168.56.10:8081`. It shows `Versi 1.1.0` and the new `Tarikh aduan` field.

**Tag and deploy to production**

22. In the left sidebar, select **Code** > **Tags**, then **New tag**.
23. In **Tag name**, type `v1.1.0`. Leave **Create from** as `main`. In **Message**, type `Release 1.1.0`.
24. Select **Create tag**.
25. In the left sidebar, select **Build** > **Pipelines**. Select the status badge of the top row, the tag `v1.1.0`.
26. Wait until the pipeline shows `Blocked` (refresh the page to see it). On the `deploy_production` job, select **Run** (▶).
27. When `deploy_production` has passed, refresh the production tab `http://192.168.56.10:8082`. It shows `Versi 1.1.0`.

### Part B — Roll back

28. A problem is reported. Treat `1.1.0` as broken. In the GitLab tab, in the left sidebar, select **Operate** > **Environments**.
29. Select **production**. The **Deployment history** tab lists two deploys: `v1.1.0` on top, `v1.0.2` below it.
30. On the older row, for `v1.0.2`, select **Rollback environment** (↺).

    ![The production deployment history with the Rollback button](img/day2/05-01-rollback-button.png)

31. GitLab asks `Rollback environment production?`. Select **Rollback environment**.

    ![The rollback confirmation](img/day2/05-02-rollback-confirm.png)

32. A new row appears at the top, `Running`, for `v1.0.2`. Wait until it shows `Success`.
33. Refresh the production tab `http://192.168.56.10:8082`: production is back on `Versi 1.0.2`. Refresh the staging tab: staging still has `1.1.0`, so the team can find the problem there while users are safe.

> **Recap:** a bad release is not a crisis when going back takes one click. The tag is the release; production is just a link you can move.

**Checkpoint ✅** Port 8082 shows `1.0.2` after the rollback; **Deploy** > **Releases** lists `v1.0.2` and `v1.1.0`; the production **Deployment history** shows three deploys.

**Extra, if you finish early: fix forward as v1.1.1.** The real problem: the form can be sent without a date.

*The fix, on the branch `hotfix/require-date`*

1. In the left sidebar, select **Code** > **Repository**. The branch selector shows `main`.
2. Select **app.js**, then **Edit** > **Edit single file**.
3. Find this line (about line 18):
   ```javascript
     var wajib = ['nama', 'emel', 'kategori', 'aduan'];
   ```
4. Add `'tarikh'` after `'emel'`, so the line reads:
   ```javascript
     var wajib = ['nama', 'emel', 'tarikh', 'kategori', 'aduan'];
   ```
5. Select **Commit changes**.
6. In **Commit message**, type `Require complaint date`.
7. Under **New branch**, replace the suggested name with `hotfix/require-date`.
8. Make sure **Create a merge request for this change** is ticked, and select **Commit changes**.
9. On the `New merge request` form, leave `Assignee` and `Reviewer` empty (they show `Unassigned`), then select **Create merge request**. Do not select **Merge** yet: the version change comes first.

*The version, on the same branch*

10. In the left sidebar, select **Code** > **Repository**.
11. Select the branch selector (it shows `main`) and choose **hotfix/require-date**.
12. Select **VERSION**, then **Edit** > **Edit single file**.
13. Change `1.1.0` to `1.1.1`.
14. Select **Commit changes**. In **Commit message**, type `Bump version to 1.1.1`.
15. Keep `Commit to the current hotfix/require-date branch`. Select **Commit changes**.

*Merge, tag and deploy*

16. In the left sidebar, select **Code** > **Merge requests**, then **Require complaint date**.
17. Wait until it shows `Pipeline #… passed`, then select **Merge**. If the button says **Set to auto-merge**, select it.
18. In the left sidebar, select **Build** > **Pipelines**. Wait until the top row, on `main`, shows `Passed`.
19. In the left sidebar, select **Code** > **Tags**, then **New tag**.
20. In **Tag name**, type `v1.1.1`. Leave **Create from** as `main`. In **Message**, type `Release 1.1.1`. Select **Create tag**.
21. In the left sidebar, select **Build** > **Pipelines**. Select the status badge of the top row, the tag `v1.1.1`.
22. Wait until the pipeline shows `Blocked` (refresh the page to see it). On the `deploy_production` job, select **Run** (▶).
23. When `deploy_production` has passed, refresh the production tab `http://192.168.56.10:8082`. It shows `Versi 1.1.1`.

*Test the fix*

24. On port 8082, fill in every field except `Tarikh aduan`, then select **Hantar aduan**. The form says `Sila lengkapkan semua ruangan.`

---

## Topic 6 — Inside GitLab's database (PostgreSQL)

**Goal:** look at the data GitLab keeps, with read-only queries, and understand why you never change it by hand.

**Open:** PowerShell on your laptop. You open the SSH session as `latihan` in 6.1.

GitLab keeps nearly everything — users, projects, merge requests, tags, releases, settings — in a PostgreSQL database called `gitlabhq_production`. The repositories themselves live in Git (Gitaly), not in the database.

### 6.1 — Open the database console

1. On your laptop, open **PowerShell** (Start menu, type `PowerShell`, press **Enter**).
2. Type:
   ```powershell
   ssh latihan@192.168.56.10
   ```
3. Type the password `Latihan@2026` (nothing appears while you type) and press **Enter**. The prompt changes to `latihan@gitlab-lab:~$`. Keep this window open: Topics 7–9 use it too.
4. Open the GitLab PostgreSQL console:
   ```bash
   sudo gitlab-psql
   ```
   The prompt changes to `gitlabhq_production=#`.
5. Check the version:
   ```sql
   SELECT version();
   ```
   ```text
   PostgreSQL 17.x on x86_64-pc-linux-gnu ...
   ```

### 6.2 — Read-only queries

Type each query ending with a semicolon, then **Enter**.

1. The users `root` made on Day 1:
   ```sql
   SELECT id, username, state FROM users ORDER BY id;
   ```
   ```text
    id | username | state
   ----+----------+--------
     1 | root     | active
     2 | aminah   | active
     3 | farid    | active
     4 | siti     | active
     5 | kumar    | active
     6 | GitLabDuo | active
   ```
   `GitLabDuo` is a built-in bot account that GitLab creates by itself; nobody in the lab made it.
2. The projects:
   ```sql
   SELECT id, name, path FROM projects;
   ```
3. The releases the pipeline created in Topics 4 and 5:
   ```sql
   SELECT tag, name FROM releases ORDER BY created_at;
   ```
4. How big the whole database is:
   ```sql
   SELECT pg_size_pretty(pg_database_size('gitlabhq_production'));
   ```
5. Leave the console:
   ```sql
   \q
   ```

> **Never** change GitLab's tables with `UPDATE`, `INSERT` or `DELETE`. One wrong change can break the whole instance in ways that are very hard to find and fix. To change data, use the web interface, the API, or the `gitlab-rails` tools — they keep every related table in step. These queries only **read**, which is safe.

### 6.3 — Are all database migrations applied?

Every GitLab version changes the database a little; each change is a *migration*. Before an upgrade (Day 3), the administrator checks that all of them have run:

```bash
sudo gitlab-rake db:migrate:status | tail -n 5
```
It takes about a minute to start. The last lines look like this:
```text
   up     20261007171127  Change ai gateway timeout seconds default
   up     20261007171157  Backfill ai gateway timeout seconds default
   up     20261013104217  Add kind to audit events instance streaming event type filters
   up     20261016070913  Add repository storage to p knowledge graph code indexing tasks
```
Every line should start with `up`. A `down` line means a migration has not run.

**Checkpoint ✅** You listed the lab users and the releases `v1.0.2` and `v1.1.0` from the database, read its size, and can say why you never edit GitLab's tables by hand.

---

## Topic 7 — Backup

**Goal:** take a full backup and the separate configuration backup, know what each contains, and copy a backup off the VM.

**Open:** the SSH session as `latihan`.

A GitLab backup has **two parts** that you must take and keep together:

| Part | Command | Contains |
|---|---|---|
| Data backup | `sudo gitlab-backup create` | Database, repositories, uploads, CI artifacts. |
| Config backup | `sudo gitlab-ctl backup-etc` | `/etc/gitlab`: `gitlab.rb` and, crucially, `gitlab-secrets.json`. |

The data backup **does not** include `/etc/gitlab`. Without `gitlab-secrets.json`, a restored backup cannot read its own encrypted data. Many people forget this. Always keep both parts together.

### 7.1 — Take the data backup

1. Run:
   ```bash
   sudo gitlab-backup create
   ```
   It prints each step and takes a minute or two. Near the end it warns that `gitlab.rb` and `gitlab-secrets.json` `are not included in this backup` (that is what 7.2 is for). The last lines name the backup:
   ```text
   Backup 1797149123_2026_12_13_19.4.11 is done.
   ```
2. See the file it made:
   ```bash
   sudo ls -lh /var/opt/gitlab/backups/
   ```
   ```text
   -rw------- 1 git git 990K Dec 13 16:06 1797149123_2026_12_13_19.4.11_gitlab_backup.tar
   ```
   The name is `<timestamp>_<date>_<version>_gitlab_backup.tar`. The version in the name matters: you can only restore a backup into the **same** GitLab version.

### 7.2 — Take the configuration backup

1. Run:
   ```bash
   sudo gitlab-ctl backup-etc
   ```
   It lists the files it packs, including `/etc/gitlab/gitlab.rb` and `/etc/gitlab/gitlab-secrets.json`, and ends with:
   ```text
   Configuration backup archive complete: /etc/gitlab/config_backup/gitlab_config_1797149206_2026_12_13.tar
   ```
2. Look:
   ```bash
   sudo ls -lh /etc/gitlab/config_backup/
   ```

### 7.3 — Copy a backup off the VM

A backup on the same disk as GitLab is lost if the disk is lost. Copy it to your laptop.

1. First make the data backup readable so `scp` can fetch it (it is owned by `git`, mode `600`):
   ```bash
   sudo sh -c 'cp /var/opt/gitlab/backups/*_gitlab_backup.tar /home/latihan/'
   sudo chown latihan:latihan /home/latihan/*_gitlab_backup.tar
   ```
   The `sh -c '…'` matters: only root can look inside the backups folder, so the `*` (all backup files) must be read by root, not by `latihan`.
2. Open a second **PowerShell** window on your laptop (Start menu, type `PowerShell`, press **Enter**). Keep the SSH window open.
3. In the new window, go to your Downloads folder:
   ```powershell
   cd $HOME\Downloads
   ```
4. Copy the backup down:
   ```powershell
   scp latihan@192.168.56.10:/home/latihan/*_gitlab_backup.tar .
   ```
   Type the password `Latihan@2026` (nothing appears while you type) and press **Enter**.
5. Check the file is there:
   ```powershell
   dir *_gitlab_backup.tar
   ```
   It lists one `..._19.4.11_gitlab_backup.tar`. You can close this second window.

### 7.4 — Schedule and retention (read, do not run)

On a real server you schedule the backup and limit how many are kept:

```bash
# Run daily at 02:00 — edit root's cron with: sudo crontab -e
0 2 * * * /opt/gitlab/bin/gitlab-backup create CRON=1
```

```ruby
# In /etc/gitlab/gitlab.rb — keep backups for 7 days (in seconds):
gitlab_rails['backup_keep_time'] = 604800
```

> **Later, in production:** send the backup off the server entirely — another machine, or object storage — and test a restore regularly. A backup you have never restored is not yet a backup.

**Checkpoint ✅** `/var/opt/gitlab/backups/` holds a `..._19.4.11_gitlab_backup.tar`, a config backup exists in `/etc/gitlab/config_backup/`, and a copy of the data backup is on your laptop.

---

## Topic 8 — Restore

**Goal:** restore the instance from the backup you just took, and confirm GitLab is healthy afterwards.

**Waiting time:** about 20 minutes: the restore (about 6 minutes), the restart (2–3 minutes of `502`) and the health check (about 7 minutes).

**Open:** the SSH session as `latihan`, and the browser as `aminah`.

Restoring overwrites the current data with the backup. In this lab that is safe — the backup matches what is there now. You practise the exact steps so a real restore is routine.

### 8.1 — Restore the data

1. Stop the two services that write data, so nothing changes during the restore:
   ```bash
   sudo gitlab-ctl stop puma
   sudo gitlab-ctl stop sidekiq
   ```
2. Confirm they are down and the rest are up:
   ```bash
   sudo gitlab-ctl status
   ```
3. Restore, naming the backup **without** the `_gitlab_backup.tar` ending. Use the real name from Topic 7.1:
   ```bash
   sudo gitlab-backup restore BACKUP=1797149123_2026_12_13_19.4.11
   ```
   It asks `Do you want to continue (yes/no)?` twice: first before it removes all existing database tables, then near the end before it rebuilds the `authorized_keys` file. Type `yes` each time. On this VM it takes about 6 minutes and ends with `Restore task is done.`

   > **`ERROR: must be owner of extension pg_trgm`?** The restore prints six lines like this (for `pg_trgm`, `btree_gist` and `amcheck`) near the start of the database restore. They are expected with the built-in PostgreSQL and do no harm: the restore carries on.

### 8.2 — Reconfigure, restart, check

1. Apply the configuration and restart everything:
   ```bash
   sudo gitlab-ctl reconfigure
   sudo gitlab-ctl restart
   ```
2. Wait until GitLab is back: refresh the browser until the page loads. A `502` page means Puma is still starting. This takes 2–3 minutes.
3. Then run GitLab's own health check:
   ```bash
   sudo gitlab-rake gitlab:check SANITIZE=true
   ```
   On this VM it takes about 7 minutes. Read the lines: each should end `yes`, `OK` or `skipped`, for example `Internal API available: OK` and `Sidekiq: ... Running? ... yes`.

   > **`Internal API available: FAILED` or `Running? ... no`?** The check ran before GitLab had finished starting. Wait a minute and run it again.
4. Sign in as `aminah`, open the project, and check that the merge requests, tags and releases from this morning are all there.

> **Restore only into the same version.** This backup says `19.4.11`. You can restore it into a GitLab `19.4.11` only. After an upgrade, this backup is no longer usable — which is why you always take a fresh backup straight after upgrading (Day 3).

> **On a real server:** after restoring onto a *new* machine, you also put back `gitlab-secrets.json` and `gitlab.rb` from the config backup (Topic 7.2) **before** `reconfigure`. On this VM they never left, so you did not need to.

**Checkpoint ✅** After the restore, `gitlab:check` passes, and the project still shows its releases and the merged merge requests from this morning.

---

## Topic 9 — Practical: a backup saves the day

**Goal:** prove a backup works by deleting real data and bringing it back.

**Waiting time:** about 12 minutes: the restore (about 6 minutes), `reconfigure` (about 2 minutes), then 2–3 minutes of `502` after the restart.

**Open:** the SSH session as `latihan`; GitLab as `root` and as `aminah`.

### 9.1 — Take a fresh backup

1. In SSH:
   ```bash
   sudo gitlab-backup create
   ```
   Note the new file name in `/var/opt/gitlab/backups/`.

### 9.2 — The "accident": delete the project

Deleting a project in GitLab takes two steps. The first only schedules it for deletion in 30 days. The second deletes it for good. `root` does both, so the data is really gone and the restore has something to prove.

1. Open a private window (in Chrome or Edge press **Ctrl+Shift+N**; in Firefox **Ctrl+Shift+P**) and go to `http://192.168.56.10`.
2. In **Username or primary email**, type `root`. In **Password**, type `Latihan@JDN2026`. Select **Sign in**.
3. Go to `http://192.168.56.10/jdn/aplikasi/sistem-aduan`.
4. In the left sidebar, select **Settings** > **General**.
5. Next to **Advanced**, select **Expand**.
6. Scroll down to `Delete project` and select **Delete**. The dialog says the project goes into `a pending deletion state for 30 days`. Type `jdn/aplikasi/sistem-aduan` and select **Yes, delete project**.
7. GitLab renames the project `sistem-aduan-deletion_scheduled-1` and keeps it. To open it again, at the top of the page select **Search or go to…** and type `sistem-aduan`.
8. In the results, select **sistem-aduan-deletion_scheduled-1**.
9. In the left sidebar, select **Settings** > **General**. Next to **Advanced**, select **Expand**. `root` now sees **Restore** and **Delete permanently**.
10. Select **Delete permanently**. The dialog says the project will be deleted `immediately` and `This action cannot be undone`. Type the path it shows, `jdn/aplikasi/sistem-aduan-deletion_scheduled-1`, and select **Yes, delete project**.
11. Confirm it is gone: in your normal window (as `aminah`), open `http://192.168.56.10/jdn/aplikasi/sistem-aduan`. GitLab shows `404: Page not found`.

> **On a real server:** the 30-day wait is a safety net. If someone deletes a project by mistake, an administrator opens it and selects **Restore**: no backup needed. Only **Delete permanently** really loses the data, and then only a backup brings it back.

### 9.3 — Restore and prove it is back

1. In SSH, stop the writers:
   ```bash
   sudo gitlab-ctl stop puma
   sudo gitlab-ctl stop sidekiq
   sudo gitlab-ctl status
   ```
   The `puma` and `sidekiq` lines must start with `down:`.

   > **`timeout: run: sidekiq … want down, got TERM`?** Sidekiq was still busy (here, with the project `root` just deleted). Run `sudo gitlab-ctl stop sidekiq` again until it says `ok: down: sidekiq`. Never start the restore while Sidekiq is still running.
2. Restore from the backup `latihan` took in 9.1, then start everything again:
   ```bash
   sudo gitlab-backup restore BACKUP=<the name from 9.1, without _gitlab_backup.tar>
   sudo gitlab-ctl reconfigure
   sudo gitlab-ctl restart
   ```
   Type `yes` at both confirmations, as in Topic 8.
3. Wait until the browser loads GitLab again (2–3 minutes). As `aminah`, open `http://192.168.56.10/jdn/aplikasi/sistem-aduan`. The project is back, with its files, merge requests, tags and releases.

**Checkpoint ✅** The deleted project `jdn/aplikasi/sistem-aduan` is fully back after the restore, including its releases `v1.0.2` and `v1.1.0`.

---

## End of Day 2 — what you should have

- A pipeline (`.gitlab-ci.yml` on `main`) that runs `test` and `build` on every change, deploys `main` to staging automatically, and deploys `v…` tags to production by hand.
- A resolved merge conflict, a rebased branch and a reverted MR in the project history.
- The masked, protected CI/CD variable `NOTIFY_TOKEN`.
- Staging (port 8081) on `1.1.0`, and production (port 8082) rolled back to `1.0.2` (or on `1.1.1` if you did the extra).
- Releases `v1.0.2` and `v1.1.0`, made by the pipeline.
- A full backup and a config backup taken, a backup copied to your laptop, and a restore done after a real deletion.

**Security recap**
- Secrets go in masked/protected CI/CD variables, never in `.gitlab-ci.yml`.
- A backup is two parts (data + `/etc/gitlab`), and it must go off the server.
- Never edit GitLab's database tables by hand.

**Extra, if you finish early**
- Open the `build` job's artifact browser and read `build/version.txt`.
- As `kumar` (Reporter), try to open **Build** > **Pipeline editor**. What is missing, and why?

**End of the day: shut the VM down.** In your SSH session:
```bash
sudo poweroff
```
Wait until the VirtualBox Manager shows `Powered Off`.

**Tomorrow (Day 3):** you plan a GitLab upgrade, add a second runner, run routine health checks, fix planted faults, and recover from a disaster — discovering why the time of your last backup matters.

---

## Command cheat-sheet

| Command | What it does |
|---|---|
| `sudo gitlab-psql` | Open the GitLab PostgreSQL console (read-only queries) |
| `sudo gitlab-rake db:migrate:status \| tail` | Check database migrations are applied |
| `sudo gitlab-backup create` | Take a full data backup |
| `sudo gitlab-ctl backup-etc` | Back up `/etc/gitlab` (config + secrets) |
| `sudo gitlab-ctl stop puma` / `stop sidekiq` | Stop the writers before a restore |
| `sudo gitlab-backup restore BACKUP=<name>` | Restore from a backup (same version only) |
| `sudo gitlab-ctl reconfigure` / `restart` | Apply config, then restart services |
| `sudo gitlab-rake gitlab:check SANITIZE=true` | Health check after a restore |
| `scp latihan@192.168.56.10:/home/latihan/*.tar .` | Copy a backup to your laptop (run on the laptop) |
