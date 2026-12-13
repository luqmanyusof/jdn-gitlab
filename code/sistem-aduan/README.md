# Sistem Aduan

A small complaint portal for the Unit Khidmat Pelanggan of a fictional Jabatan Digital Negara unit. It is the practice application for the course *Penyelenggaraan Release Management Tool - GitLab*.

The app is static (HTML, CSS, JavaScript), so it needs no build tools.

## Files

| File | Purpose |
|---|---|
| `index.html` | The complaint form |
| `style.css` | Page styling |
| `app.js` | Shows the version and checks the form |
| `VERSION` | The current version, `MAJOR.MINOR.PATCH` |
| `CHANGELOG.md` | What changed in each version |
| `tests/check.sh` | Quick checks run by the pipeline |
| `scripts/deploy.sh` | Deploys a build to staging or production |

## How a release works

1. Change the code on a branch and open a merge request.
2. A Maintainer reviews and merges it into `main`.
3. `main` is deployed to staging automatically: http://192.168.56.10:8081
4. Update `VERSION` and `CHANGELOG.md`, then a Maintainer creates a tag such as `v1.0.1`.
5. The tag pipeline builds the release; production is deployed by hand: http://192.168.56.10:8082
