# arr-box

A Docker Compose setup for a self-hosted media server and \*arr automation stack, built for **Fedora** (with an optional secondary drive mounted at `/media`).

## Included Services

All 13 services defined in `compose.yaml`:

| Service | Container | Purpose | Ports |
| :--- | :--- | :--- | :--- |
| **Prowlarr** | `prowlarr` | Indexer manager | `9696:9696` |
| **Sonarr** | `sonarr` | TV show management | `8989:8989` |
| **Radarr** | `radarr` | Movie management | `7878:7878` |
| **Bazarr** | `bazarr` | Subtitle management | `6767:6767` |
| **qBittorrent VPN** | `qbittorrent` | Torrent client with WireGuard (`dyonr/qbittorrentvpn`) | `8008:8080` |
| **FlareSolverr** | `flaresolverr` | Proxy server to bypass Cloudflare challenges | `${PORT:-8191}:8191` |
| **Jellyfin** | `jellyfin` | Open-source media server | `8096:8096`, `8920:8920`, `7359:7359/udp`, `1900:1900/udp` |
| **Plex** | `plex` | Media server (`network_mode: host`) | Host networking |
| **Ombi** | `ombi` | Media request portal *(not needed if using Doplarr)* | `3579:3579` |
| **Overseerr** | `overseerr` | Media request portal *(noted as only needed for Doplarr)* | `5055:5055` |
| **Doplarr** | `doplarr` | Discord bot for media requests | *(none)* |
| **Wizarr** | `wizarr` | User invitation management | `5690:5690` |
| **Mafl** | `mafl` | Service dashboard/homepage | `3000:3000` |

## Directory Structure

All containers store persistent data under `/media`, except `mafl`, which mounts `./mafl` from the repository directory:

```text
/media/
├── config/
│   ├── bazarr/
│   ├── doplarr/
│   ├── flaresolverr/
│   ├── jellyfin/Library/
│   ├── ombi/
│   ├── overseerr/
│   ├── plex/Library/Application Support/Plex Media Server/
│   ├── prowlarr/
│   ├── qbittorrent/
│   ├── radarr/
│   ├── sonarr/
│   └── wizarr/database/
├── downloads/
├── Movies/
└── TV/
```

The repository also includes `mafl/` (dashboard config), `tailscale-state/`, `compose.yaml`, and `setup.sh`.

## Prerequisites

* **Fedora** (`setup.sh` uses `dnf5` syntax and targets Fedora 44)
* Optional secondary drive mounted at `/media`
* A **WireGuard** VPN configuration for `qbittorrentvpn`
* Discord bot token and API keys if you plan to run `doplarr`

## Setup

### 1. Clone the repository

```bash
git clone -b 0.2.1-a https://github.com/sarahrose1833/arr-box.git
cd arr-box
```

### 2. Mount your media drive (optional)

If you are using a separate drive for media and app configs, mount it at `/media` before running `setup.sh`. If you don't have a separate drive, `setup.sh` creates `/media` automatically.

### 3. Install Docker and prepare directories

Run `setup.sh` to remove conflicting Fedora Docker packages, add the official Docker CE repository, upgrade packages, install Docker and Docker Compose, enable the Docker service, and move/create the `/media` directories:

```bash
chmod +x setup.sh
./setup.sh
```

### 4. Configure `compose.yaml`

Before starting the stack:

* **Timezone & Permissions:** Override `PUID`, `PGID`, and `TZ` in a `.env` file or directly in `compose.yaml` (defaults: `PUID=1000`, `PGID=1000`, `TZ=Etc/UTC`).
* **qBittorrent VPN:** Place your WireGuard config inside `/media/config/qbittorrent/` and verify `LAN_NETWORK` matches your local subnet (default: `192.168.1.0/24`). Make sure WireGuard is properly configured before torrenting to avoid ISP notices.
* **Doplarr (optional):** Fill in `DISCORD__TOKEN`, `OVERSEERR__API`, `RADARR__API`, and `SONARR__API`. Internal URLs are preconfigured using Docker service names (`http://overseerr:5055`, `http://radarr:7878`, `http://sonarr:8989`).
* **Mafl Dashboard (optional):** Edit `mafl/config.yml` to replace the existing `estrogen.qzz.io` links and router/NAS entries with your own URLs and services.
* **Optional Services:** Comment out any services you don't need (for example, `ombi` if you use `doplarr`/`overseerr`, or either `plex` or `jellyfin`).

### 5. Start the stack

Launch the containers with:

```bash
docker compose up -d
```

To check status or view logs:

```bash
docker compose ps
docker compose logs -f
```

## Accessing Services

Once running, the web UIs are available on your host IP at:

* **Mafl:** `http://<host>:3000`
* **Jellyfin:** `http://<host>:8096`
* **Plex:** `http://<host>:32400/web` *(uses host networking)*
* **Sonarr:** `http://<host>:8989`
* **Radarr:** `http://<host>:7878`
* **Prowlarr:** `http://<host>:9696`
* **Bazarr:** `http://<host>:6767`
* **qBittorrent:** `http://<host>:8008`
* **Ombi:** `http://<host>:3579`
* **Overseerr:** `http://<host>:5055`
* **Wizarr:** `http://<host>:5690`
* **FlareSolverr:** `http://<host>:8191`

## Notes

* **Reverse Proxy:** No reverse proxy (such as Nginx Proxy Manager) is included in `compose.yaml`; configure one separately if exposing services over HTTPS.
* **State & Config Safety:** Verify no personal state, database files, or secrets are tracked inside `tailscale-state/` or `config/` before publishing forks.

## License

The bundled software images are governed by their respective upstream licenses (primarily GPL v2.0 / GPL v3.0, with qBittorrent under its own license).
