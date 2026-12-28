# Homelab service migration to NixOS

## Docker versions vs. Nix package versions

| Service           |                 Docker version observed | Nix package state     |
| ----------------- | --------------------------------------: | --------------------- |
| OpenCloud         |                                 `8.1.0` | Up to date            |
| Immich            |                                 `3.1.0` | Up to date            |
| Immich PostgreSQL | `14.19`; `vchord 0.4.3`, `vector 0.8.1` | Up to date            |
| Jellyfin          |                              `10.11.11` | Up to date            |
| Komga             |                                `1.28.1` | Up to date            |
| Prowlarr          |                            `2.7.0.5723` | Up to date            |
| qBittorrent       |                                 `5.3.0` | Up to date            |
| Sonarr            |                           `4.0.20.3014` | Up to date            |
| Radarr            |                           `6.4.4.10685` | Up to date            |
| Suwayomi          |                              `2.4.2435` | Outdated: `2.1.1867`  |
| Vaultwarden       |                                `1.37.4` | Up to date            |
| SilverBullet      |                 `2.9.0` (`runtime-api`) | Up to date            |
| Backrest          |                                `1.14.1` | Up to date, no module |
| Excalidash        |                                         | Not avaiable          |
