# Penyelenggaraan Release Management Tool — GitLab

*Run a GitLab server and ship software through it. A hands-on 3-day course.*

You run your own GitLab server in a VirtualBox VM on your laptop. You set it up as its administrator, ship a small complaint app (`sistem-aduan`) through merge requests, tags, pipelines and releases, then look after the server: backups, restores, runners, routine checks, faults and a disaster.

**GitLab** = the server that holds the code, merge requests and pipelines · **VM** = virtual machine · **MR** = merge request · **CI/CD** = continuous integration and delivery · **SSH** = Secure Shell

## The 3 days

- **[Day 1 — Administration & Release Workflow Basics](day1.md)**: install the lab VM, look inside the server, users and permissions, the first two releases through merge requests and tags.
- **[Day 2 — CI/CD Releases, then Maintenance Begins](day2.md)**: branches and merge conflicts, a CI/CD pipeline with staging and production, releases and rollback, GitLab's database, backup and restore.
- **[Day 3 — Everyday Git, Runners and Recovery](day3.md)**: work from Windows with VS Code and Fork and fix four everyday Git problems, add a runner, routine checks, fix real faults, and a final release that a disaster takes away.

**Before Day 1:** do the section "Before the course" in [Day 1](day1.md): install VirtualBox and import the lab VM. The download is large.

## How to read the notes

- Every topic has a **Goal**, numbered **steps**, and a **Checkpoint ✅** you can verify.
- **Bold** = something you click, select or press. `Grey` = something you look for on the screen, or type exactly.
- Each day starts with a VirtualBox snapshot, so a lab that goes wrong costs you a minute, not a morning.

## Repository structure

```
day1.md  day2.md  day3.md   one file per day
img/day1 … img/day3          screenshots used in the notes
code/sistem-aduan/           the starter app (also inside the lab VM)
```

The sign-in details in the notes exist only inside the lab VM.
