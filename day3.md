# Day 3 — Everyday Git, Runners and Recovery

> **Morning as a developer, afternoon as the administrator:** you work on a new project from Windows with VS Code and Fork and fix four everyday Git problems. Then you add a runner, build a routine check list, fix real faults, and finish with a release that a disaster takes away, so you see what a backup can and cannot save.
> **Carry-over from Day 2:** GitLab 19.4.11 is running; project `jdn/aplikasi/sistem-aduan` has its pipeline (`test`, `build`, `deploy_staging`, `deploy_production`, `release`), releases `v1.0.2` and `v1.1.0`; staging (port 8081) is on `1.1.0` and production (port 8082) on `1.0.2`.

## Before you start

> **How to read these notes**
> - **Bold** = something you click, select or press: select **Save changes**, press **Enter**.
> - `Grey` = something you look for on the screen, or type exactly: the page shows `Pipeline`, type `aminah`.

- [ ] The VM `gitlab-lab` is powered off in the VirtualBox Manager (you shut it down at the end of Day 2).
- [ ] Your laptop is plugged in and will not sleep while the course runs.
- [ ] A web browser, and PowerShell for the SSH (Secure Shell) sessions.
- [ ] The installers for Git for Windows, Visual Studio Code and Fork, downloaded or on the trainer's USB drive. You install them in Topic 1.1.

New words in today's notes:

| Word | Meaning |
|---|---|
| Clone | A full copy of a project, with its history, on your own computer. |
| Commit | One saved step in the project's history, with a short message. It stays on your computer until you push. |
| Push / Pull | Push sends your commits to the server. Pull brings the server's new commits to you. |
| Fetch | Ask the server what is new, without changing your files. |
| Rebase | Replay your commits on top of the newest version of a branch. |
| Stash | A drawer for unfinished changes, so you can work on something else first. |
| Git client | A program with buttons for Git. Today you use Fork. |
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

## Topic 1 — Work like a developer: VS Code and Fork

**Goal:** work on a project from Windows the way a developer does (clone, edit, commit, push, pull), and fix four everyday Git problems in a Git client.

**Open:** GitLab as `root` in your normal window (from "Start the day"). The steps below tell you when to open the private window, Fork and VS Code.

On Days 1 and 2 most changes were made in the browser. Developers rarely work like that. They keep a copy of the project on their own computer, change it there, and send the changes to the server:

```text
Windows laptop                                        VM gitlab-lab
C:\latihan\direktori-farid   ── push ──►   ┌──────────────────────────────┐
                             ◄── pull ──   │ GitLab                       │
C:\latihan\direktori-siti    ── push ──►   │ jdn/aplikasi/                │
                             ◄── pull ──   │   direktori-pegawai          │
                                           └──────────────────────────────┘
```

Two developers, `farid` and `siti`, work on a small staff directory, `direktori-pegawai`. Your laptop plays both of them, with one folder each. `aminah` is the Maintainer: she creates the project and merges.

| Program | What you use it for |
|---|---|
| **Visual Studio Code** | Edit the files. |
| **Fork** | Every Git action: clone, commit, push, pull, and fixing problems. |
| **GitLab** (browser) | Create the project, open merge requests (MRs) and merge. |

> **Which folder am I in?** Before you edit or commit, look at the name: the Fork tab and the VS Code title bar both show `direktori-farid` or `direktori-siti`.

### 1.1 — Install the three programs

1. Install **Git for Windows** (from `git-scm.com`, or the trainer's USB drive). Keep every option as it is.
2. Install **Visual Studio Code** (from `code.visualstudio.com`, or the USB drive). Keep every option as it is.
3. Install **Fork** (from `fork.dev`, or the USB drive).
4. Open **Fork**. The first time, it shows `Welcome to Fork` and asks for `User Information`. Type your own name and email, keep the other fields as they are, and select the button that closes the window.
5. Open a new **PowerShell** window (Start menu, type `PowerShell`, press **Enter**). Leave the SSH window as it is.
6. The lab server uses plain `http://`, which Git for Windows refuses for GitLab. Allow it for this one address:
   ```powershell
   git config --global credential.http://192.168.56.10.provider generic
   git config --global credential.http://192.168.56.10.allowUnsafeRemotes true
   ```
7. Check both settings:
   ```powershell
   git config --global --get-regexp 192.168.56.10
   ```
   ```text
   credential.http://192.168.56.10.provider generic
   credential.http://192.168.56.10.allowunsaferemotes true
   ```

> **Never do this for a real server.** Over `http://` your password travels unencrypted. A real GitLab uses `https://`, and then you do not need step 6 at all.

> **Fork is paid software** with a free evaluation. The evaluation is enough for this course; to keep using it at work, buy a licence.

### 1.2 — `aminah` creates the project

1. Open a private window: in Chrome or Edge press **Ctrl+Shift+N**; in Firefox press **Ctrl+Shift+P**. Go to `http://192.168.56.10`.
2. In **Username or primary email**, type `aminah`. In **Password**, type `JDN@Lab26`. Select **Sign in**. Keep this private window open all day: `aminah` uses it in Topics 1, 2, 4 and 5.
3. In the private window, go to `http://192.168.56.10/jdn/aplikasi`.
4. Select **Create project**, then **Create blank project**.
5. Fill in:

   | Field | Value |
   |---|---|
   | **Project name** | `direktori-pegawai` |
   | `Project URL` | `jdn/aplikasi` (already selected) |
   | `Project slug` | `direktori-pegawai` (filled in for you) |
   | **Visibility Level** | **Private** |

6. Leave **Initialize repository with a README** ticked. This time the project must not be empty, so that there is a `main` branch to clone.

   ![Create blank project form for direktori-pegawai with README ticked](img/day3/01-01-create-project.png)
7. Select **Create project**. The project page opens with one file, `README.md`.

`farid` and `siti` are Developers in the group `jdn` (Day 1), so they can already use this project. GitLab also protects `main` by itself: a Developer cannot push to it.

### 1.3 — `farid` and `siti` clone the project

To clone is to copy the whole project, with its history, from the server to your laptop.

**`farid`**

1. In **Fork**, select **File** > **Clone...**.
2. Fill in:

   | Field | Value |
   |---|---|
   | **Repository Url** | `http://farid@192.168.56.10/jdn/aplikasi/direktori-pegawai.git` |
   | **Parent Folder** | `C:\latihan` |
   | **Name** | `direktori-farid` |

   ![Fork clone window filled in for farid](img/day3/01-02-fork-clone.png)
3. Select **Clone**. Fork makes the folder `C:\latihan` by itself.
4. A sign-in window opens. Sign in as `farid`, with the password `JDN@Lab26`.
5. Fork opens a tab named `direktori-farid`. It shows one commit, `Initial commit`.

**`siti`**

6. Select **File** > **Clone...** again.
7. Fill in:

   | Field | Value |
   |---|---|
   | **Repository Url** | `http://siti@192.168.56.10/jdn/aplikasi/direktori-pegawai.git` |
   | **Parent Folder** | `C:\latihan` |
   | **Name** | `direktori-siti` |

8. Select **Clone**. A new sign-in window opens. Sign in as `siti`, with the password `JDN@Lab26`.
9. Fork opens a second tab, `direktori-siti`.

> **Why `farid@` and `siti@` in the address?** Windows remembers one password for each name, so both can work from the same laptop. On your own laptop you are one person and leave it out.

**Put the right name on the commits**

10. In **PowerShell**, tell Git who works in each folder:
    ```powershell
    git -C C:\latihan\direktori-farid config user.name "Farid"
    git -C C:\latihan\direktori-farid config user.email "farid@jdn.lab"
    git -C C:\latihan\direktori-siti config user.name "Siti"
    git -C C:\latihan\direktori-siti config user.email "siti@jdn.lab"
    ```
    These settings apply only inside those two folders. Your own name from 1.1 stays for everything else.

**Open both folders in VS Code**

11. Open **Visual Studio Code**. Select **File** > **Open Folder...**, choose `C:\latihan\direktori-farid`, and select **Select Folder**.
12. VS Code asks `Do you trust the authors of the files in this folder?`. Select **Yes, I trust the authors**.
13. Select **File** > **New Window**. In the new window, open `C:\latihan\direktori-siti` the same way.

### 1.4 — A normal day: branch, commit, push, merge, pull

`farid` writes the first version of the page.

**Make a branch**

1. In Fork, select the tab `direktori-farid`.
2. In the toolbar, select **Branch**. The window `Create Branch` opens.
3. In **Branch name**, type `feature/senarai-pegawai`. Tick **Check out after create**. Select **Create and Checkout**.

   In the left sidebar, `Branches` now has a folder `feature` with `senarai-pegawai` in it. The tick next to a name marks the active branch.

   > **The button says only Create?** Then **Check out after create** is not ticked. Tick it: without it you stay on `main`.

**Write the files**

4. In VS Code, go to the `direktori-farid` window. Select **File** > **New Text File**, then paste:
   ```html
   <!DOCTYPE html>
   <html lang="ms">
   <head>
     <meta charset="utf-8">
     <title>Direktori Pegawai</title>
     <link rel="stylesheet" href="style.css">
   </head>
   <body>
     <h1>Direktori Pegawai</h1>
     <ul id="senarai"></ul>
     <footer>Hubungi meja bantaun</footer>
     <script src="app.js"></script>
   </body>
   </html>
   ```
5. Press **Ctrl+S**. In **File name**, type `index.html`. Check that the folder is `C:\latihan\direktori-farid`, and select **Save**.
6. Select **File** > **New Text File** and paste:
   ```css
   body { font-family: sans-serif; margin: 40px; }
   ```
7. Press **Enter** at the end of the line, so that the file ends with an empty line. Press **Ctrl+S**, type `style.css`, and select **Save**.
8. Select **File** > **New Text File** and paste:
   ```javascript
   const pegawai = [
     { nama: "Aminah", jawatan: "Ketua Unit" },
     { nama: "Farid", jawatan: "Pembangun Sistem" },
     { nama: "Siti", jawatan: "Pembangun Sistem" },
     { nama: "Kumar", jawatan: "Penguji Sistem" },
   ];

   const senarai = document.getElementById("senarai");
   for (const p of pegawai) {
     const li = document.createElement("li");
     li.textContent = p.nama + " - " + p.jawatan;
     senarai.appendChild(li);
   }
   ```
9. Press **Ctrl+S**, type `app.js`, and select **Save**.
10. In File Explorer, open `C:\latihan\direktori-farid` and double-click **index.html**. The browser shows `Direktori Pegawai` and four names.

**Commit and push**

11. In Fork, on the tab `direktori-farid`, select **Local Changes** in the left sidebar. The three new files are listed under `Unstaged`.
12. Select all three files (select the first, hold **Shift**, select the last), then select **Stage**. They move to `Staged`: these files go into the next commit.
13. In **Commit subject**, type `Add staff list page`.

    ![Fork Local Changes with three staged files and a commit subject](img/day3/01-04-fork-commit.png)
14. Select **Commit 3 Files**. The commit exists on the laptop only: GitLab does not know about it yet.

    > **Yellow bar `Consider adding a .gitignore file to your repository`?** Ignore it, here and later. It is only a tip, and it disappears when you commit.
15. In the toolbar, select **Push**. In the window, keep everything as it is and select **Push**. The branch is now on GitLab.

**`aminah` merges**

On a real team `farid` would open his own MR. Here `aminah` does it, so that nobody has to keep signing in and out.

16. In the private window (`aminah`), go to `http://192.168.56.10/jdn/aplikasi/direktori-pegawai`.
17. In the left sidebar, select **Code** > **Merge requests**, then **New merge request**.
18. Under `Source branch`, select **Select source branch** and choose **feature/senarai-pegawai**. `Target branch` already shows `main`.

    ![New merge request page with the source branch chosen](img/day3/01-05-new-merge-request.png)
19. Select **Compare branches and continue**.
20. Leave `Assignee` and `Reviewer` empty. Select **Create merge request**.
21. Select **Merge**. Wait until the page shows `Merged`.

    > **The button says Set to auto-merge, or Merge does nothing?** GitLab is still checking the new MR. Wait about 20 seconds, press **F5**, and select **Merge**.

**Everybody pulls**

`main` on the server has the new page. The two copies of `main` on the laptop do not, until each person pulls.

22. In Fork, on the tab `direktori-farid`, double-click **main** under `Branches` in the left sidebar. `main` becomes the active branch.
23. In the toolbar, select **Pull**. In the window, keep everything as it is and select **Pull**.
24. Select the tab `direktori-siti`. `main` is already active. Select **Pull** in the toolbar, then **Pull** in the window.
25. In VS Code, look at the `direktori-siti` window: `index.html`, `style.css` and `app.js` are there now.

> **This is the whole daily loop:** pull `main` → new branch → edit → commit → push → MR → pull `main` again. The four problems below are what happens when something gets in the way.

### 1.5 — Problem 1: the push is rejected

`farid` and `siti` work on the same branch. `siti` pushes first, and `farid` does not know.

**`farid` starts the branch**

1. In Fork, select the tab `direktori-farid`. In the toolbar, select **Branch**. In **Branch name**, clear the box and type `feature/gaya`. Select **Create and Checkout**.

   > **Why clear the box first?** Fork fills in the start of your last branch name, for example `feature/`. If you only add to it, you get `feature/feature/gaya`.

2. In the VS Code window `direktori-farid`, open **style.css**. On line 2, add:
   ```css
   h1 { color: navy; }
   ```
3. Press **Enter** at the end of the line, then **Ctrl+S**.
4. In Fork, select **Local Changes**. Select **style.css**, then **Stage**. In **Commit subject**, type `Colour the heading`. Select **Commit 1 File**.
5. Select **Push** in the toolbar, then **Push** in the window.

**`siti` joins the branch, and pushes**

6. Select the tab `direktori-siti`. In the toolbar, select **Fetch**, then **Fetch** in the window. Fetch only asks the server what is new; it changes none of your files.
7. In the left sidebar, open `Remotes` > `origin` > `feature` with the small arrows, and double-click **gaya**. The window `Track Remote Branch` opens. Keep the name `feature/gaya` and select **Track**.
8. In the VS Code window `direktori-siti`, open **index.html**. Click at the end of line 9 (`<h1>Direktori Pegawai</h1>`), press **Enter**, and add:
   ```html
   <p>Unit Khidmat Digital</p>
   ```
9. Press **Ctrl+S**.
10. In Fork, select **Local Changes**. Select **index.html**, then **Stage**. In **Commit subject**, type `Add unit name`. Select **Commit 1 File**.
11. Select **Push** in the toolbar, then **Push** in the window. It works: the server had nothing that `siti` did not have.

**`farid` pushes, and is rejected**

12. In the VS Code window `direktori-farid`, in **style.css**, on line 3, add:
    ```css
    footer { color: gray; }
    ```
13. Press **Enter** at the end of the line, then **Ctrl+S**.
14. In Fork, select the tab `direktori-farid`, then **Local Changes**. Select **style.css**, then **Stage**. In **Commit subject**, type `Colour the footer`. Select **Commit 1 File**.
15. Select **Push** in the toolbar, then **Push** in the window. Fork shows the window `Git Error`. The important line is:
    ```text
    ! [rejected]        feature/gaya -> feature/gaya (fetch first)
    ```

    ![Fork showing the rejected push](img/day3/01-06-push-rejected.png)

    The server has a commit that `farid` does not have. Git refuses, because his push would throw `siti`'s work away.

    > **It says `(non-fast-forward)`?** Same problem, same fix: Fork had already fetched `siti`'s commit in the background.

**The fix: pull with rebase, then push**

16. Select **Close**. In the toolbar, select **Pull**.
17. In the window, tick **Rebase instead of merge**, then select **Pull**.

    ![Fork pull window with Rebase instead of merge ticked](img/day3/01-07-pull-rebase.png)
18. Select **All Commits** in the left sidebar. `Add unit name` by `Siti` is there, and `Colour the footer` by `Farid` sits on top of it.
19. Select **Push** in the toolbar, then **Push** in the window. This time it works.

> **The tick stays.** Fork remembers **Rebase instead of merge** for the next pull. Leave it ticked; the pulls below work the same.

> **Never use force push to get past a rejected push.** It makes the server look like your laptop, and the other person's commits disappear.

**`aminah` merges, everybody pulls**

20. In the private window, select **Code** > **Merge requests** > **New merge request**. Choose the source branch **feature/gaya**. Select **Compare branches and continue**, then **Create merge request**, then **Merge**. Wait for `Merged`.
21. In Fork, on the tab `direktori-farid`, double-click **main**, then select **Pull** and **Pull**.
22. On the tab `direktori-siti`, double-click **main**, then select **Pull** and **Pull**.

### 1.6 — Problem 2: both changed the same line

On Day 2 `aminah` resolved a conflict in the browser. Now `siti` resolves her own, on her laptop, before she pushes.

**`farid` changes the heading, and his change is merged**

1. In Fork, on the tab `direktori-farid`, select **Branch**. In **Branch name**, clear the box and type `change/tajuk-farid`. Select **Create and Checkout**.
2. In the VS Code window `direktori-farid`, open **index.html**. Change line 9 to:
   ```html
     <h1>Direktori Pegawai Jabatan</h1>
   ```
3. Press **Ctrl+S**.
4. In Fork, select **Local Changes**. Select **index.html**, then **Stage**. In **Commit subject**, type `Change heading to Jabatan`. Select **Commit 1 File**.
5. Select **Push**, then **Push** in the window.
6. In the private window (`aminah`), select **Code** > **Merge requests** > **New merge request**. Choose **change/tajuk-farid**. Select **Compare branches and continue**, then **Create merge request**, then **Merge**. Wait for `Merged`.

**`siti` changes the same line**

`siti` has not pulled, so her `main` still has the old heading.

7. In Fork, on the tab `direktori-siti`, select **Branch**. In **Branch name**, clear the box and type `change/tajuk-siti`. Select **Create and Checkout**.
8. In the VS Code window `direktori-siti`, open **index.html**. Change line 9 to:
   ```html
     <h1>Direktori Pegawai Digital</h1>
   ```
9. Press **Ctrl+S**.
10. In Fork, select **Local Changes**. Select **index.html**, then **Stage**. In **Commit subject**, type `Change heading to Digital`. Select **Commit 1 File**. Do not push yet.

**`siti` brings her branch up to date, and meets the conflict**

11. Select **Fetch** in the toolbar, then **Fetch** in the window.
12. In the left sidebar, under `Remotes` > `origin`, right-click **main** and select **Rebase 'change/tajuk-siti' on 'origin/main'...**. This puts `siti`'s commit on top of the newest `main`.
13. The window warns `Rebase will cause conflicts`. That is expected: select **Rebase**.
14. Fork stops halfway and opens the window `Merge Conflict`. Select **Close**.
15. Make the Fork window full screen, so that the next part fits. Select **Local Changes**, then **index.html**. Fork shows two boxes, both ticked: `change/tajuk-siti` with the commit `Change heading to Digital`, and `origin/main` with `Change heading to Jabatan`.
16. The team agrees on `Digital`. Remove the tick next to `origin/main`.

    ![Fork merge conflict with only change/tajuk-siti ticked](img/day3/01-08-conflict.png)
17. Select **Choose change/tajuk-siti**. **index.html** moves to `Staged`: the conflict is solved.
18. Select **Continue Rebase**, at the bottom right.
19. In VS Code, look at line 9 of **index.html** in the `direktori-siti` window: it says `Direktori Pegawai Digital`, and no line starts with `<<<<<<<`.

> **Need a bit of both versions?** In step 16, keep both ticks and select **Merge**. Fork opens the two files side by side, with the result below. Choose the parts you want, then select **Resolve**.

> **Lost in the middle of a rebase?** Select **Abort**, at the top right. Everything goes back to how it was before step 12, and you can start again.

**Push and merge**

20. Select **Push**, then **Push** in the window.
21. In the private window, select **Code** > **Merge requests** > **New merge request**. Choose **change/tajuk-siti**. Select **Compare branches and continue**, then **Create merge request**, then **Merge**. GitLab reports no conflict: `siti` already solved it. Wait for `Merged`.
22. In Fork, on the tab `direktori-farid`, double-click **main**, then select **Pull** and **Pull**.
23. On the tab `direktori-siti`, double-click **main**, then select **Pull** and **Pull**.

> **Fetch and rebase before you push.** Then the conflict is solved by the person who knows the change, not by whoever merges.

### 1.7 — Problem 3: committed on the wrong branch

`farid` forgets to make a branch and commits straight on `main`.

1. In Fork, select the tab `direktori-farid`. `main` is the active branch. Do not make a new branch.
2. In the VS Code window `direktori-farid`, open **index.html**. Change line 5 to:
   ```html
     <title>Direktori Pegawai JDN</title>
   ```
3. Press **Ctrl+S**.
4. In Fork, select **Local Changes**. Select **index.html**, then **Stage**. In **Commit subject**, type `Change the page title`. Select **Commit 1 File**.
5. Select **Push**, then **Push** in the window. GitLab refuses, and Fork shows `Git Error` with this line:
   ```text
   remote: GitLab: You are not allowed to push code to protected branches on this project.
   ```

   ![Fork showing that the push to main is refused](img/day3/01-09-push-protected.png)

   The work is good; it is only in the wrong place. Pulling does not help here.

**The fix: give the commit its own branch, then put `main` back**

6. Select **Close**. Select **Branch** in the toolbar. In **Branch name**, clear the box and type `feature/tajuk-halaman`. Select **Create and Checkout**. The new branch starts at the commit `farid` just made, so the work is safe on it.
7. Select **Push**, then **Push** in the window. The new branch is accepted.
8. In the left sidebar, double-click **main**. This `main` still has the extra commit.
9. Select **All Commits**. Find the commit labelled `origin/main`: that is what the server has. Right-click it and select **Reset 'main' to Here...**.
10. In **Reset type**, choose **Hard**. Select **Reset**.

    ![Fork reset window with Reset type Hard](img/day3/01-10-reset-main.png)
11. `main` and `origin/main` are now on the same commit, and `Change the page title` is only on `feature/tajuk-halaman`.

> **Hard reset throws work away.** It is safe here because the commit is already on another branch, and pushed. Always do step 6 before step 10.

**Merge it the right way**

12. In the private window, select **Code** > **Merge requests** > **New merge request**. Choose **feature/tajuk-halaman**. Select **Compare branches and continue**, then **Create merge request**, then **Merge**. Wait for `Merged`.
13. In Fork, on the tab `direktori-farid`, select **Pull** and **Pull**. `main` now has the new title, through an MR.

### 1.8 — Problem 4: an urgent fix in the middle of other work

`siti` is halfway through adding phone extensions when a user reports a spelling mistake on the page: `bantaun` should be `bantuan`. It must be fixed now.

**Half-finished work**

1. In Fork, select the tab `direktori-siti`. `main` is the active branch. Select **Pull** and **Pull**.
2. Select **Branch**. In **Branch name**, clear the box and type `feature/telefon`. Select **Create and Checkout**.
3. In the VS Code window `direktori-siti`, open **app.js**. Change line 11 to:
   ```javascript
     li.textContent = p.nama + " - " + p.jawatan + " - " + p.telefon;
   ```
4. Press **Ctrl+S**.
5. In File Explorer, open `C:\latihan\direktori-siti` and double-click **index.html**. Every name ends in `undefined`, because the numbers are not in the list yet. This is not ready to commit.

**Put it aside with a stash**

A stash is a drawer for unfinished work: your files go back to the last commit, and the changes wait in the drawer.

6. In Fork, select **Stash** in the toolbar. In **Message**, type `telefon half done`. Select **Save Stash**.

   ![Fork save stash window](img/day3/01-11-save-stash.png)
7. Look at line 11 of **app.js** in VS Code: the old line is back. In Fork, the left sidebar lists `telefon half done` under `Stashes`.

**The urgent fix**

8. Double-click **main** in the left sidebar.
9. Select **Branch**. In **Branch name**, clear the box and type `hotfix/ejaan`. Select **Create and Checkout**.
10. In VS Code, open **index.html** in the `direktori-siti` window. On line 12, change `bantaun` to `bantuan`. Press **Ctrl+S**.
11. In Fork, select **Local Changes**. Select **index.html**, then **Stage**. In **Commit subject**, type `Fix spelling in footer`. Select **Commit 1 File**.
12. Select **Push**, then **Push** in the window.
13. In the private window, select **Code** > **Merge requests** > **New merge request**. Choose **hotfix/ejaan**. Select **Compare branches and continue**, then **Create merge request**, then **Merge**. Wait for `Merged`. The fix is in, and nothing half-finished went with it.

**Take the work out of the drawer**

14. In Fork, on the tab `direktori-siti`, double-click **telefon** under `Branches` > `feature`.
15. In the left sidebar, under `Stashes`, right-click `telefon half done` and select **Apply...**. Tick **Delete stash after applying** and select **Apply**.

    ![Fork apply stash window](img/day3/01-12-apply-stash.png)
16. In VS Code, line 11 of **app.js** has `p.telefon` again. Replace lines 2–5 with:
    ```javascript
      { nama: "Aminah", jawatan: "Ketua Unit", telefon: "samb. 101" },
      { nama: "Farid", jawatan: "Pembangun Sistem", telefon: "samb. 102" },
      { nama: "Siti", jawatan: "Pembangun Sistem", telefon: "samb. 103" },
      { nama: "Kumar", jawatan: "Penguji Sistem", telefon: "samb. 104" },
    ```
17. Press **Ctrl+S**. Refresh **index.html** in the browser: every name has an extension.
18. In Fork, select **Local Changes**. Select **app.js**, then **Stage**. In **Commit subject**, type `Show phone extensions`. Select **Commit 1 File**.
19. Select **Push**, then **Push** in the window.
20. In the private window, select **Code** > **Merge requests** > **New merge request**. Choose **feature/telefon**. Select **Compare branches and continue**, then **Create merge request**, then **Merge**. Wait for `Merged`.
21. In Fork, on the tab `direktori-siti`, double-click **main**, then select **Pull** and **Pull**. Refresh **index.html** in the browser: the page has the extensions and the correct spelling `bantuan`.

    ![The finished staff directory page](img/day3/01-13-finished-page.png)

### 1.9 — Which fix for which problem

| What you see | What happened | What you do |
|---|---|---|
| `rejected … (fetch first)` | Somebody pushed to your branch before you. | **Pull** with **Rebase instead of merge**, then **Push**. |
| A conflict during rebase | Two people changed the same line. | Choose a version, **Continue Rebase**, then **Push**. |
| `not allowed to push code to protected branches` | You committed on `main`. | New branch, push it, then reset `main` to `origin/main`. |
| Urgent work, but your files are half done | — | **Stash**, do the fix on its own branch, apply the stash. |

**Checkpoint ✅** In GitLab, **Code** > **Merge requests** > **Merged** in `direktori-pegawai` lists seven MRs, and the page on `siti`'s `main` shows four names with extensions and `Hubungi meja bantuan`.

---

## Topic 2 — Look after the runners

**Goal:** add a second runner to the project, register it on the server, and pause and resume it.

**Open:** the private window where `aminah` is signed in (Topic 1.2; if you closed it, open a new private window and sign in as `aminah` with `JDN@Lab26`); the SSH session as `latihan`.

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
| Backup | `sudo ls -lh /var/opt/gitlab/backups/` | a new file this week, copied off the server |

**Checkpoint ✅** `gitlab:check` passes, and a new backup ending in `_19.4.11` is in `/var/opt/gitlab/backups/`.

---

## Topic 4 — Troubleshooting

**Goal:** use the checks from Topic 3 to find and fix problems that really happen on GitLab servers: three together, and two more if there is time.

**Waiting time:** about 5 minutes: GitLab needs 2–5 minutes to come back after fault 3. The optional fault 4 adds 5–10 minutes.

**Open:** the SSH session as `latihan`; GitLab as `root`, and as `aminah` in a private browser window.

The trainer's script breaks one thing at a time. It tells you only that something is broken: you find out what. Work through each fault: symptom → look → fix → confirm. Faults 4 and 5 are optional: do them if you finish early, or on your own after the course.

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

### 4.4 — Fault 4 (optional)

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

### 4.5 — Fault 5 (optional)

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
   In Topic 3.2 it was about `44%`. A full disk stops the database, backups and uploads, so this is urgent even though nothing is broken yet.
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

**Checkpoint ✅** Faults 1–3 are fixed: the runner is running, production deploys work, and GitLab loads. If you did the optional ones, `farid` is active and the disk has its free space back.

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
7. Select the branch selector above the files and choose **feature/hardware-category**.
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

14. In the left sidebar, select **Code** > **Repository**. Select the branch selector and choose **feature/hardware-category**.
15. Select **VERSION**, then **Edit** > **Edit single file**.
16. Replace the version in the file with `1.2.0`.
17. Select **Commit changes**. In **Commit message**, type `Bump version to 1.2.0`.
18. Keep `Commit to the current feature/hardware-category branch`. Select **Commit changes**.

**Add the entry in `CHANGELOG.md`**

19. In the left sidebar, select **Code** > **Repository**. Select the branch selector and choose **feature/hardware-category**.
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
31. Select **Merge**.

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

1. Restore from the backup `latihan` took in Topic 3.4, exactly as on Day 2 Topic 8:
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

To finish, re-create the release: repeat 5.1 from step 1 to step 40. It goes faster the second time: on the lab VM the whole release took about 7 minutes. Look at the merge request number: it has the same number as the merge request that was lost, because GitLab's counters came back from the backup too. **Deploy** > **Releases** lists `v1.2.0`, `v1.1.0` and `v1.0.2` again.

**Checkpoint ✅** The project is back from the backup, you can say why `v1.2.0` was missing, and `v1.2.0` is released again.

---

## Topic 6 — Wrap-up: your maintenance routine (concept)

**Goal:** leave with a routine you can use on your own GitLab.

| When | What |
|---|---|
| Every day | Backup runs (cron), and the file is copied off the server. Services are up. |
| Every week | The check list from Topic 3.5. |

> **On a real server, also:** HTTPS with a real certificate, outgoing email (so users get notifications and password resets), backups stored on another machine, and monitoring that warns you before the disk fills.

---

## End of Day 3 — what you should have

- A second project, `direktori-pegawai`, cloned to Windows, with four everyday Git problems solved in Fork.
- Two runners, `runner-lab-1` and `runner-lab-2`, both online.
- A weekly check list, and at least three faults found and fixed.
- `v1.2.0` released, lost in a disaster, and released again after a restore.

**Security recap**
- A runner token is a secret: treat it like a password.
- Backups restore only into the same GitLab version.
- Never reset or force push over work that is not safe on another branch.
- A backup that stays on the server is lost with the server.

**End of the course: shut the VM down.** In your SSH session:
```bash
sudo poweroff
```
