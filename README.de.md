# JDownloader 2 Web (Docker / Unraid)

[English](README.md) | **Deutsch**

[JDownloader 2](https://jdownloader.org/) mit einer aufgeräumten, handytauglichen Weboberfläche, alles in einem Container. JDownloader selbst kommt aus [jlesage/docker-jdownloader-2](https://github.com/jlesage/docker-jdownloader-2).

`ghcr.io/riseitg/docker-jdownloader2:latest` (amd64 und arm64)

- Links einfügen, Ordner wählen, und sie starten von selbst, oder vorher im Linksammler prüfen
- Fortschritt, Geschwindigkeit und Restzeit pro Paket und Datei
- Pausieren, fortsetzen, neu starten, entfernen (auf Wunsch mit Dateien), Tempolimit, Anzahl gleichzeitiger Downloads
- Das eigene Fenster von JDownloader im Browser auf einem zweiten Port, für Captchas, Accounts und Einstellungen
- Ein Login für beide Seiten
- Funktioniert auf dem Handy, helles und dunkles Design

Die Weboberfläche ist auf Englisch.

## Installation auf Unraid

### Variante A: Template installieren (empfohlen)

Aktuelle Unraid-Versionen haben das Feld „Template Repositories“ nicht mehr. Die Template-Datei wird deshalb einmalig auf den USB-Stick kopiert:

1. In Unraid oben rechts das **Terminal** öffnen (Symbol `>_`) und ausführen:

   ```bash
   wget -O /boot/config/plugins/dockerMan/templates-user/my-JDownloader2.xml \
     https://raw.githubusercontent.com/riseitG/docker-jdownloader2/main/unraid/jdownloader2.xml
   ```

2. **Docker** → **Add Container** → im Dropdown **Template** unter *User templates* **JDownloader2** auswählen.
3. Ein **Password** eintragen (mindestens 8 Zeichen), Pfade prüfen → **Apply**.
4. WebUI über das Container-Symbol öffnen (Standard: `http://<unraid-ip>:30500`). Der erste Start dauert ein paar Minuten, weil JDownloader seine Updates lädt.

Das Template muss nur einmal installiert werden. Spätere Image-Updates zeigt Unraid von selbst als „Update ready“ an.

### Variante B: Manuell

**Add Container** → Repository `ghcr.io/riseitg/docker-jdownloader2:latest`, Ports `30500` und `5800`, Pfade `/config` und `/output`, Variablen `USER_ID=99`, `GROUP_ID=100`, `UMASK=0000`, `WEB_USERNAME` und `WEB_PASSWORD`.

## Docker / Docker Compose

```sh
docker run -d \
  --name JDownloader2 \
  -p 30500:30500 -p 5801:5800 \
  -e USER_ID=99 -e GROUP_ID=100 -e TZ=Europe/Berlin \
  -e WEB_USERNAME=admin -e WEB_PASSWORD=<Passwort> \
  -v /pfad/zu/config:/config \
  -v /pfad/zu/downloads:/output \
  ghcr.io/riseitg/docker-jdownloader2:latest
```

Oder mit [docker-compose.yml](docker-compose.yml): `docker compose up -d`. Danach `http://<host>:30500` im Browser öffnen.

## Ports, Pfade und Variablen

| Port | |
|---|---|
| `30500` | Weboberfläche |
| `5800` | Eigenes Fenster von JDownloader (im Template auf dem Server: `5801`). Nur erreichbar, wenn `WEB_PASSWORD` gesetzt ist |

| Pfad | Inhalt |
|---|---|
| `/output` | Downloads |
| `/config` | JDownloader mit Einstellungen, Accounts und Logs. Die Weboberfläche speichert ihren Login in `/config/webui` |

| Variable | Standard | |
|---|---|---|
| `WEB_USERNAME` / `WEB_PASSWORD` | `admin` / leer | Login für beide Seiten, Passwort mit mindestens 8 Zeichen |
| `JDWEB_FOLDERS` | `Downloads=/output` | Ordner, die unter „Save to“ zur Wahl stehen (siehe unten) |
| `JDWEB_TRUST_PROXY` | `0` | `1` = die Seite wird immer über einen Reverse Proxy geöffnet |
| `JDOWNLOADER_MAX_MEM` | leer | Speicherlimit für JDownloader, z. B. `1G` |
| `DARK_MODE` | `0` | `1` = dunkles Design für das JDownloader-Fenster |
| `TZ` | `Etc/UTC` | Zeitzone, z. B. `Europe/Berlin` |
| `USER_ID` / `GROUP_ID` | `1000` / `1000` | Benutzer, unter dem alles läuft. Auf Unraid `99` / `100` (macht das Template) |
| `UMASK` | `0022` | Umask für neue Dateien. Im Template `0000` |

Die [Variablen des Basis-Images](https://github.com/jlesage/docker-jdownloader-2#environment-variables) funktionieren ebenfalls, zum Beispiel `MYJDOWNLOADER_EMAIL` und `MYJDOWNLOADER_PASSWORD`.

**Weitere Ordner:** jeden als Pfad hinzufügen, z. B. `/mnt/user/filme` → `/filme`, und eintragen: `JDWEB_FOLDERS=Downloads=/output,Filme=/filme`.

**Ohne `WEB_PASSWORD`** fragt die Weboberfläche beim ersten Besuch nach einem Setup-Code, danach legst du dort ein Passwort fest. Der Code steht im Container-Log. Das JDownloader-Fenster ist dann abgeschaltet, weil es sonst für alle offen wäre.

## Captchas, Accounts und Einstellungen

Die Weboberfläche ist zum Hinzufügen und Verwalten von Downloads da. Für alles andere das eigene Fenster von JDownloader unter `http://<unraid-ip>:5801` öffnen und mit demselben Login anmelden. Captchas lassen sich auch mit [My.JDownloader](https://my.jdownloader.org/) lösen.

## Zugriff aus dem Internet

1. **Immer `WEB_PASSWORD` setzen**, mit einem langen, zufälligen Passwort.
2. **Nur über HTTPS freigeben**, per Reverse Proxy (z. B. Nginx Proxy Manager oder SWAG) oder Cloudflare Tunnel, nie durch direktes Weiterleiten der Ports. Dafür `JDWEB_TRUST_PROXY=1` setzen.
3. Noch einfacher und sicherer, wenn nur du Zugriff brauchst: ein VPN wie Tailscale oder WireGuard.

Nach 5 falschen Passwörtern in der Weboberfläche muss eine Adresse 30 Sekunden warten, danach jedes Mal länger, bis zu 15 Minuten. Fehlversuche stehen im Container-Log. Die lokale API von JDownloader (Port 3128) hat keinen Login und antwortet nur innerhalb des Containers. Diesen Port nie freigeben.

## Umstieg von jlesage/jdownloader-2

Der AppData-Ordner ist gleich aufgebaut. Den alten Container stoppen, seinen AppData-Ordner kopieren und die Kopie für `/config` verwenden. Den Container-Pfad der Downloads (`/output`) beibehalten. Nie beide Container mit demselben Ordner laufen lassen.

## Automatische Updates

JDownloader aktualisiert sich selbst. Das Image baut [`.github/workflows/build.yml`](.github/workflows/build.yml): Der Workflow sucht täglich nach einer neuen Version des Basis-Images, testet sie, veröffentlicht sie als `:latest` und `:<Version>` und merkt sich die Version in [`UPSTREAM_VERSION`](UPSTREAM_VERSION). Auch Änderungen an `main` erzeugen ein neues Image.

### Einmalig nach dem ersten Push

1. Unter **Actions** prüfen, ob der erste Lauf grün ist.
2. GitHub → Profil → **Packages** → `docker-jdownloader2` → **Package settings** → *Change visibility* → **Public**. Sonst kann Unraid das Image nicht ohne Anmeldung laden.
3. GitHub pausiert geplante Workflows nach 60 Tagen ohne Aktivität im Repo. In dem Fall unter *Actions* wieder aktivieren.

## Entwicklung

Befehle und Aufbau des Repos stehen in der [englischen README](README.md#development).

## Lizenz / Credits

Die Weboberfläche in `app/` basiert auf [Nav Downloader](https://github.com/navjot9393/nav-downloader) 1.0.0 © The Nav Downloader authors ([MIT](app/LICENSE)), angepasst für den gemeinsamen Betrieb mit JDownloader in einem Container. Das Basis-Image stammt von [jlesage](https://github.com/jlesage/docker-jdownloader-2). Dieses Projekt steht mit beiden in keiner Verbindung, ebenso wenig mit JDownloader oder der AppWork GmbH. Probleme bitte [hier](https://github.com/riseitG/docker-jdownloader2/issues) melden.
