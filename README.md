# Raumplaner platform on Render (trial)

State: 4 December 2026 (first version: 25 November). Owners: Kraftathlet and Go.Trend. **Confidential.**

**New on 4 December:** the planner reads the floor plan of whole premises (every room, the doors between rooms, the windows), furnishes each training room for the chosen goal and shows the building in 3D with its walls; the 3D view is a light studio instead of a dark box; a sample floor plan shows all of it without any key; a button for a photorealistic image is prepared. Details: `planner/docs/PLATFORM.md`, section 12, in the main project. What you have to do for it: **set `ANTHROPIC_API_KEY`** (below).

This folder is a complete Git repository for Render: the built planner (`site/`) inside an Apache + PHP container, behind a password. Push it to a **private** repository, create a Blueprint, done.

Arabic quick guide: `DALIL-RENDER-AR.md`.

> **Packed for the web upload.** In this repository `docker/` and `site/` lie inside
> `raumplaner-site.tar.gz`, split into the parts `raumplaner-site.tar.gz.part-aa` to `-ae`, because
> GitHub's web upload takes no folders and no dot files such as `site/.htaccess`. The `Dockerfile`
> unpacks them during the build; the files are the same byte for byte as in the 4 December package,
> except one line in `site/api/building.php` and `site/api/floorplan.php`: the address of the model is
> `ANTHROPIC_BASE_URL` when that variable is set (for an AI gateway), otherwise `https://api.anthropic.com`.
> `render.yaml` keeps the **free** instance without a disk (see Cost). The dot files `.gitattributes`,
> `.gitignore` and `.dockerignore` are left out; nothing in the build depends on them. To update the
> planner, pack `docker/` and `site/` again the same way and replace the parts.

## What is in here

| Path | What it is |
|---|---|
| `site/` | The built package (`dist/raumplaner.zip` of 25 Nov 2026), with two lines of `.htaccess` adapted for Render (both marked `RENDER`) and a trial licence for the demo tenant. |
| `Dockerfile` | `php:8.3-apache` plus the Apache modules `.htaccess` needs. Nothing is compiled or bundled. |
| `docker/site.conf` | Apache site: password, health check at `/healthz`, process limits for a 512 MB instance. |
| `docker/start.sh` | Start: listens on `PORT`, writes the password file from the environment, prepares the data folder, starts Apache. |
| `render.yaml` | The Blueprint: one web service in Frankfurt, a 1 GB disk for the short codes, two environment variables. |

Not in here, on purpose: the source, the studio, the tests and `licensing/private-key.json`. The licence signing key never goes into a repository or onto a server.

## Deploy

1. Create a **private** repository (GitHub, GitLab or Bitbucket) and push the contents of this folder to it. `render.yaml` must lie in the repository's root.
2. Render dashboard: **New > Blueprint**, then **Connect** next to that repository.
3. Give the Blueprint a name. Render shows the service it will create and asks for `TRIAL_PASSWORD`. Choose one that can be typed on a headset's on-screen keyboard.
4. **Deploy Blueprint**. The first build takes a few minutes.
5. Open the service's address (`https://<name>.onrender.com`). The browser asks for user `trial` and the password.

Without a Blueprint: New > Web Service, the same repository, Docker as the runtime, region Frankfurt, health check path `/healthz`, environment variable `TRIAL_PASSWORD`, and a disk mounted on `/var/www/html/api/.data`.

## Check after the first deploy

1. `https://<name>.onrender.com/` asks for the password. With it, Kraftathlet's planner opens.
2. `/?t=demo` opens the sample dealer: light look, blue, its own products. The toolbar above the plan shows the headset and CAD buttons (its licence in `site/tenants/demo/licence.json` is signed for `*.onrender.com`, valid until 25 Nov 2027).
3. Press F12, tab Console: no red line. Tab Network, first line: the response has a `content-security-policy` header.
4. Make a plan, press "Auf anderem Gerät öffnen", then "Code erstellen". Open `/v.html` on a second device, type the code: the same plan opens in the walkthrough.
5. On a Meta Quest: browser, `/v.html`, password, code, "In VR starten". What to watch for is listed in `planner/docs/PLATFORM.md`, section 8, of the main project.

## Settings (Environment in the Render dashboard)

| Variable | Meaning |
|---|---|
| `TRIAL_PASSWORD` | Required. The container refuses to start without it. To change it: change the value, Render deploys again. |
| `TRIAL_USER` | User name, `trial` unless changed. |
| `PLANNER_ACCESS` | Leave unset. `public` switches the password off. Only after the patent attorney has cleared the walkthrough and the hand-over for the public. |
| `ANTHROPIC_API_KEY` | The key from the Claude Console (section API keys). **Needed for "Automatisch auslesen"**: the read-out of an uploaded floor plan. Without it that button is not offered and the visitor traces the plan by hand; the sample floor plan works without it. Set a monthly spend limit for the key in the Console. |
| `ANTHROPIC_BASE_URL` | Optional. Address of an Anthropic-compatible AI gateway (for example `https://<gateway>.onrender.com`). With it, the read-out goes to the gateway, and `ANTHROPIC_API_KEY` holds the gateway's key. Unset: `https://api.anthropic.com`. |
| `IMAGE_API_KEY` | Optional. A key of the image service (Black Forest Labs, FLUX). With it the toolbar shows "Fotorealistisches Bild". Leave it out until the pictures have been judged on real plans. |
| `IMAGE_MODEL` | Optional, with `IMAGE_API_KEY`: the model's name at the image service, `flux-2-pro` unless set. |

### Where the key goes

Render dashboard, the service `raumplaner-trial`, **Environment**, **Add Environment Variable**: key `ANTHROPIC_API_KEY`, value: the key. Save; Render deploys again by itself. Never put a key into a file of this repository, and never send it by chat or mail.

To check: open the planner, choose a goal, go to step 2, upload a floor plan. The choice "Automatisch auslesen" appears only when the server has the key. Each read-out is one paid request to the model; the server allows 6 per 10 minutes and 20 per day for one address and 150 per day in total (`site/api/building.php`, the first lines).

## Cost

`render.yaml` names no instance type, so Render uses its smallest paid one (0.5 CPU, 512 MB), plus a 1 GB disk. Check the current prices on render.com/pricing before deploying. A free instance works too (add `plan: free`, delete the four `disk` lines), with two drawbacks for a trial: it sleeps after 15 minutes without visitors and takes about a minute to wake, and the short codes are lost each time.

## What was tested, and what was not

Tested on 25 November 2026 and again with this build on 4 December 2026, with real Apache 2.4 and PHP 8.3 set up by the same steps as the Dockerfile, behind a stand-in for Render's load balancer (https outside, http inside, address `raumplaner-trial.onrender.com`):

- No file is served without the password (pages, code, models, data, the PHP files). `/healthz` answers without it.
- With the password, in Chrome: Kraftathlet opens with every feature; the demo tenant's signed licence is accepted; CAD export produces a drawing; the hand-over stores a plan and returns a short code; typing the code on `/v.html` opens the plan in the walkthrough; the large button starts the session on an emulated Meta Quest 3. No failed request, no console error.
- The security headers arrive, text and models are compressed, dot folders and the data folder are refused, a page of another site cannot load the code or the models.
- The stored codes survive a restart. Four Apache processes used about 80 MB.
- New on 4 December, behind the password, with the demo tenant: the sample floor plan from the button to the furnished building (six rooms, the doors inside, the windows, the furnishing per room and per goal, the one-time 3D view, the share code, the CAD file), 17 checks.
- New on 4 December, the read-out through the server: a floor plan was uploaded, `api/building.php` sent one request with the key, the picture, the instructions and the answer format, the answer became the building in the planner, and the log got its one line. The model's side was a local stand-in that returns a prepared answer (its address was changed in the test copy only, not in `site/`).
- New on 4 December, the image button: with an image key set the button appears, shows what will be sent, and shows the returned picture with the note that it is a visualisation. The image service's side was a stand-in that hands the picture back unchanged.

**Not tested: the live AI.** No key was available where this was prepared, so the model itself never saw a plan. Everything around it was tested with the stand-in described above. What no stand-in can show is how well the model reads a real plan: the first upload of a real plan with your key is the first real read, and the instructions in `site/api/building.php` will probably need tuning on a handful of real plans. If it fails, the file `api/.data/log.txt` on the disk says why in one line (for example `http-400-invalid_request_error`), without the picture and without the visitor's address. The image button (`site/api/render.php`) was never run against the image service itself: its request format follows the service's documentation and has not met the real service.

**Not tested: the Docker build itself.** There was no Docker daemon on the machine this was prepared on, so the first build on Render is the first build. The Dockerfile uses only the official image and its own documented commands; if a line fails, Render's build log names it.

Also not tested, as before: a real headset, and the real load balancer of Render (the rules no longer depend on what it sends: the https redirect is left to Render, and the health check ignores user agents).

## Good to know

- **Requests are real.** On this address Kraftathlet's planner sends a request to Kraftathlet's Make webhook, like the live site did. For a dry run add `?preview=1` to the address: nothing is sent. The demo tenant has no webhook.
- **The rate limits count all visitors together.** Behind the load balancer every visitor has the same address from the container's point of view: 20 new codes and 40 look-ups per 10 minutes in total. Enough for a trial.
- **A custom domain** needs a new licence for the demo tenant (`node tools/licence.mjs issue --tenant demo --plan dealer-pro --hosts <domain> --days 365` in the main project, then copy `planner/tenants/demo/licence.json` to `site/tenants/demo/`). Kraftathlet's own planner needs none.
- **Search engines** are kept out twice: by the password, and by `X-Robots-Tag: noindex` on every answer (`docker/site.conf`). That header also stays when `PLANNER_ACCESS=public` is set; take it out of `docker/site.conf` when the planner is meant to be found.

## Updating the planner

1. In the main project: `python -I tools/make_dist.py`, unpack the new `dist/raumplaner.zip` over `site/`.
2. Carry the two changes marked `RENDER` in `site/.htaccess` over to the new file (the http-to-https redirect is taken out; one extra line in the Referer rule).
3. Keep `site/tenants/demo/licence.json` from this folder.
4. Commit and push. Render builds and deploys.

## For the licence book

The demo licence in this folder is `LMWW3UFBR`. Add this line to `licensing/issued.csv` of the main project:

```
LMWW3UFBR;2026-11-25;demo;dealer-pro;;*.onrender.com;2027-11-25;Demo Fitnesshandel (Beispiel);Trial on Render
```
