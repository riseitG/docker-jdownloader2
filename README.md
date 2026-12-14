# JDownloader 2 Web (Docker / Unraid)

**English** | [Deutsch](README.de.md)

[JDownloader 2](https://jdownloader.org/) with a clean, phone-friendly web interface, in a single container. JDownloader itself comes from [jlesage/docker-jdownloader-2](https://github.com/jlesage/docker-jdownloader-2).

`ghcr.io/riseitg/docker-jdownloader2:latest` (amd64 and arm64)

- Paste links, pick a folder, and they start by themselves, or check them in the link grabber first
- Progress, speed and time left per package and file
- Pause, resume, restart, remove (optionally with the files), speed limit, number of simultaneous downloads
- JDownloader's own window in the browser on a second port, for captchas, accounts and settings
- One login for both pages
- Works on phones, light and dark theme

## Installation on Unraid

### Option A: Install the template (recommended)

Current Unraid versions no longer have the "Template Repositories" field, so the template file is copied onto the flash drive once:

1. Open the Unraid **Terminal** (`>_` icon, top right) and run:

   ```bash
   wget -O /boot/config/plugins/dockerMan/templates-user/my-JDownloader2.xml \
     https://raw.githubusercontent.com/riseitG/docker-jdownloader2/main/unraid/jdownloader2.xml
   ```

2. **Docker** → **Add Container** → in the **Template** dropdown, under *User templates*, select **JDownloader2**.
3. Set a **Password** (at least 8 characters), check the paths → **Apply**.
4. Open the WebUI via the container icon (default: `http://<unraid-ip>:30500`). The first start takes a few minutes, because JDownloader downloads its updates.

The template only needs to be installed once. Later image updates show up in Unraid as "Update ready" on their own.

### Option B: Manual

**Add Container** → repository `ghcr.io/riseitg/docker-jdownloader2:latest`, ports `30500` and `5800`, paths `/config` and `/output`, variables `USER_ID=99`, `GROUP_ID=100`, `UMASK=0000`, `WEB_USERNAME` and `WEB_PASSWORD`.

## Docker / Docker Compose

```sh
docker run -d \
  --name JDownloader2 \
  -p 30500:30500 -p 5801:5800 \
  -e USER_ID=99 -e GROUP_ID=100 -e TZ=Europe/Berlin \
  -e WEB_USERNAME=admin -e WEB_PASSWORD=<password> \
  -v /path/to/config:/config \
  -v /path/to/downloads:/output \
  ghcr.io/riseitg/docker-jdownloader2:latest
```

Or with [docker-compose.yml](docker-compose.yml): `docker compose up -d`. Then open `http://<host>:30500`.

## Ports, paths and variables

| Port | |
|---|---|
| `30500` | Web interface |
| `5800` | JDownloader's own window (template: `5801` on the server). Only reachable if `WEB_PASSWORD` is set |

| Path | Content |
|---|---|
| `/output` | Downloads |
| `/config` | JDownloader with its settings, accounts and logs. The web interface keeps its login in `/config/webui` |

| Variable | Default | |
|---|---|---|
| `WEB_USERNAME` / `WEB_PASSWORD` | `admin` / empty | Login for both pages, password with at least 8 characters |
| `JDWEB_FOLDERS` | `Downloads=/output` | Folders offered under "Save to" (see below) |
| `JDWEB_TRUST_PROXY` | `0` | `1` = the page is always opened through a reverse proxy |
| `JDOWNLOADER_MAX_MEM` | empty | Memory limit of JDownloader, e.g. `1G` |
| `DARK_MODE` | `0` | `1` = dark theme for the JDownloader window |
| `TZ` | `Etc/UTC` | Time zone, e.g. `Europe/Berlin` |
| `USER_ID` / `GROUP_ID` | `1000` / `1000` | User the apps run as. On Unraid `99` / `100` (the template does this) |
| `UMASK` | `0022` | Umask for created files. `0000` in the template |

The [variables of the base image](https://github.com/jlesage/docker-jdownloader-2#environment-variables) work too, for example `MYJDOWNLOADER_EMAIL` and `MYJDOWNLOADER_PASSWORD`.

**More folders:** add each one as a path, e.g. `/mnt/user/movies` → `/movies`, and list it: `JDWEB_FOLDERS=Downloads=/output,Movies=/movies`.

**Without `WEB_PASSWORD`,** the web interface asks for a setup code on the first visit and lets you choose a password there. The code is in the container log. The JDownloader window is off in that case, because it would be open to everyone.

## Captchas, accounts and settings

The web interface covers adding and managing downloads. For everything else, open JDownloader's own window at `http://<unraid-ip>:5801` and sign in with the same login. Captchas can also be solved with [My.JDownloader](https://my.jdownloader.org/).

## Access from the internet

1. **Always set `WEB_PASSWORD`**, with a long random password.
2. **Only expose it via HTTPS**, through a reverse proxy (e.g. Nginx Proxy Manager or SWAG) or a Cloudflare Tunnel, never by forwarding the ports directly. Set `JDWEB_TRUST_PROXY=1` for it.
3. Even simpler and safer, if only you need access: a VPN such as Tailscale or WireGuard.

After 5 wrong passwords in the web interface, an address has to wait 30 seconds, then longer each time, up to 15 minutes. Failed logins are shown in the container log. JDownloader's local API (port 3128) has no login and only answers inside the container. Never publish it.

## Switching from jlesage/jdownloader-2

The AppData folder has the same layout. Stop the old container, make a copy of its AppData folder and use the copy for `/config`. Keep the container path of the downloads (`/output`). Never run both containers on the same folder.

## Automatic updates

JDownloader updates itself. The image is rebuilt by [`.github/workflows/build.yml`](.github/workflows/build.yml): it checks every day for a new release of the base image, tests it, publishes it as `:latest` and `:<version>`, and records the version in [`UPSTREAM_VERSION`](UPSTREAM_VERSION). Changes to `main` also produce a new image.

### One-time setup after the first push

1. Under **Actions**, check that the first run is green.
2. GitHub → profile → **Packages** → `docker-jdownloader2` → **Package settings** → *Change visibility* → **Public**. Otherwise Unraid cannot pull the image without logging in.
3. GitHub pauses scheduled workflows after 60 days without activity in the repo. If that happens, re-enable it under *Actions*.

## Development

```bash
docker build -t docker-jdownloader2 .                     # build the image
cd app
bash dev/run-dev.sh                                         # web interface with a fake JDownloader, port 30599
python3 -m unittest discover -s tests -v                  # tests, needs Linux or macOS
```

```
Dockerfile               jlesage/jdownloader-2 + Python + web interface
docker/entrypoint.sh     one login for both pages, starts the base image
docker/enable-api.sh     switches on JDownloader's local API at every start
docker/startapp.sh       keeps the password out of JDownloader's logs
docker/webui.sh          starts the web interface
app/server.py            web server, login, forwards actions to JDownloader
app/static/              the web page
app/tests/, app/dev/     tests and fake JDownloader
docker-compose.yml       running without the Unraid template
unraid/                  Unraid template + icon
```

## License / Credits

The web interface in `app/` is based on [Nav Downloader](https://github.com/navjot9393/nav-downloader) 1.0.0 © The Nav Downloader authors ([MIT](app/LICENSE)), changed to run together with JDownloader in one container. The base image is made by [jlesage](https://github.com/jlesage/docker-jdownloader-2). This project is not affiliated with either of them, nor with JDownloader or AppWork GmbH. Please report problems [here](https://github.com/riseitG/docker-jdownloader2/issues).
