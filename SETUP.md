# CalHeatScore data site: setup

This repository has two branches:

- **`main`** holds the publisher: `publish_calheatscore_kml.py`, `run_publish.bat`, `requirements.txt` and this guide. You edit it in GitHub Desktop like any repository.
- **`gh-pages`** holds the published site. The Windows server replaces it twice a day, and GitHub Pages serves it at https://brooke-bell.github.io/chs-data-preview/

Each run of the publisher pulls the live CalHeatScore data, builds the site (Day files, 7-day file, map images, GeoJSON, shapefile, landing page) and pushes it to `gh-pages` as a single fresh commit. Old copies of the files aren't kept, so the repository doesn't grow with every update.

**Only ever work on `main` in GitHub Desktop.** Never switch to, pull or push `gh-pages`. Because the server replaces that branch every run, any local copy of it falls out of sync immediately. GitHub Desktop may list `origin/gh-pages` among the branches; leave it alone.

## 1. Create the repository

1. On github.com, click **New repository**. Name it `chs-data-preview`, set it to **Public** (GitHub Pages on a free account needs a public repository), tick **Add a README file**, and click **Create repository**.
2. In GitHub Desktop, choose **File → Clone Repository**, pick `brooke-bell/chs-data-preview` and click **Clone**.
3. Copy these files into the cloned folder: `publish_calheatscore_kml.py`, `run_publish.bat`, `requirements.txt`, `SETUP.md` and `.gitignore`.
4. In GitHub Desktop, commit them to `main` (for example "Add CalHeatScore publisher") and click **Push origin**.

The `.gitignore` file keeps the access token, logs, the built site and the server's Python environment out of the repository.

## 2. Create a GitHub access token

The server needs permission to push to the repository.

1. On github.com, go to **Settings → Developer settings → Personal access tokens → Fine-grained tokens**, and click **Generate new token**.
2. Name it something like "CalHeatScore server", and pick an expiration date. **Note the date**: when the token expires, updates stop until you make a new one.
3. Under **Repository access**, choose **Only select repositories** and pick `chs-data-preview`.
4. Under **Permissions → Repository permissions**, set **Contents** to **Read and write**.
5. Click **Generate token** and copy it. GitHub shows it only once.

## 3. Set up the server

The server runs the publisher from its own copy of `main`, so updating it later is one command.

1. Install **Python 3** from python.org. On the first screen tick **Add python.exe to PATH**, then choose **Customize installation** and tick **Install Python for all users**.
2. Install **Git for Windows** from git-scm.com, with the default options.
3. Open a new Command Prompt and copy the repository to the server:

   ```
   git clone https://github.com/brooke-bell/chs-data-preview.git C:\CalHeatScore
   cd C:\CalHeatScore
   ```

4. Create the Python environment and install the packages:

   ```
   python -m venv venv
   venv\Scripts\python.exe -m pip install -r requirements.txt
   ```

   If `python` isn't recognized, use the full path to the installed `python.exe` in the first command, for example `"C:\Program Files\Python313\python.exe" -m venv venv`.

5. Create `C:\CalHeatScore\github_token.txt` containing only the token from step 2. For example, open Notepad, paste the token and save it in that folder with that name.
6. Test it: double-click `run_publish.bat`. A run takes a minute or two, mostly the upload. When it's done, the last line of `publish.log` should include "Pushed to brooke-bell/chs-data-preview (branch gh-pages)".

## 4. Turn on GitHub Pages

The first successful run creates the `gh-pages` branch. Then, in the repository on github.com:

1. Go to **Settings → Pages**.
2. Under **Build and deployment**, choose **Deploy from a branch**, then the **gh-pages** branch and the **/ (root)** folder, and click **Save**.

The site appears at https://brooke-bell.github.io/chs-data-preview/ a minute or two later.

## 5. Schedule it in Task Scheduler

1. Open **Task Scheduler** and choose **Create Task** (not "Create Basic Task").
2. **General** tab: name it "CalHeatScore data publish". Choose **Run whether user is logged on or not**, using the same Windows account you set things up with.
3. **Triggers** tab: add two triggers, **Daily at 5:30 AM** and **Daily at 8:30 AM**, shortly after each CalHeatScore update. Optionally add a third at **9:15 AM** as a backup; a repeat run just republishes the same data.
   These times are in the server's own time zone. If the server isn't set to Pacific time, convert them.
4. **Actions** tab: **Start a program**. Program: `C:\CalHeatScore\run_publish.bat`. Start in: `C:\CalHeatScore`.
5. **Settings** tab: tick **Stop the task if it runs longer than** and choose **30 minutes**.
6. Click **OK** and enter the account's password when asked.

To test the schedule, right-click the task and choose **Run**.

## Updating the publisher

1. On your own computer, edit the files in GitHub Desktop, commit to `main` and push, as with any repository.
2. On the server, open Command Prompt and run:

   ```
   cd C:\CalHeatScore
   git pull
   ```

   The next scheduled run uses the new version. Make all changes this way, including changes to `run_publish.bat`, rather than editing the files on the server, or `git pull` will refuse to overwrite them.

## Checking on it

In Task Scheduler, the task's **Last Run Result** shows how the last run went:

| Result | Meaning |
|---|---|
| `0x0` | Published |
| `0x1` | The CalHeatScore data looked incomplete, or the run failed partway. Nothing changed on the site; see `publish.log` |
| `0x3` | The site was built but the push to GitHub failed: usually an expired token or no internet. See `publish.log` |
| `0x9` | `run_publish.bat` couldn't find the Python environment. Check the `set "PYTHON=..."` line |

If the data hadn't refreshed yet when the script ran, the log says "layer may not have refreshed yet" and the site keeps the previous forecast's dates.

## Changing settings

Settings live in `run_publish.bat`. Useful options:

| Option | Effect |
|---|---|
| `--refresh-times 06:00,09:00` | When Google Earth re-downloads the files (Pacific time). Default 05:45 and 08:45; keep these a little after the Task Scheduler times |
| `--credit "..."` | Credit line on the page, readme and map images |
| `--contact name@agency.gov` | Contact email shown on the page |
| `--simplify 0.0002` | Simplifies ZIP outlines (about 20 m) to make every file smaller |
| `--no-png`, `--no-gis` | Skip the map images, or the GeoJSON and shapefile |

## GitHub limits to keep in mind

- **Site size:** GitHub Pages sites can be up to 1 GB. This site is about 100 MB, which is why it keeps no archive of past forecasts.
- **Traffic:** Pages sites have a soft limit of 100 GB of downloads a month. Each Day file is about 12 MB, so that's roughly 8,000 Day-file downloads a month. If traffic grows past that, `--simplify` shrinks the files.
- **Repository size:** each push replaces the previous site, and GitHub cleans up the old copies over time. Check the repository's size occasionally in its settings.
