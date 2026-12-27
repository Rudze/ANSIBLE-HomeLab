<h2 align="center">
  ANSIBLE HomeLab
</h2>

---

<div align="center">
  <img alt="ansible-playbook run on the home server" src="./assets_readme/images/background.png" />
</div>

<br/>

<div align="center">

<a href="https://forthebadge.com"><img alt="forthebadge" src="https://forthebadge.com/badges/built-with-love.svg" height="35" /></a> &nbsp;
<a href="https://www.ansible.com"><img alt="Ansible" src="https://img.shields.io/badge/Ansible-EE0000?style=for-the-badge&logo=ansible&logoColor=white" height="35" /></a> &nbsp;
<a href="https://www.docker.com"><img alt="Docker" src="https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white" height="35" /></a> &nbsp;
<a href="https://www.postgresql.org"><img alt="PostgreSQL" src="https://img.shields.io/badge/PostgreSQL_17-4169E1?style=for-the-badge&logo=postgresql&logoColor=white" height="35" /></a> &nbsp;
<a href="https://www.haproxy.org"><img alt="HAProxy" src="https://img.shields.io/badge/HAProxy-106DA9?style=for-the-badge&logoColor=white" height="35" /></a> &nbsp;
<a href="https://www.debian.org"><img alt="Debian" src="https://img.shields.io/badge/Debian_13-A81D33?style=for-the-badge&logo=debian&logoColor=white" height="35" /></a> &nbsp;
<a href="https://neoforged.net"><img alt="Minecraft NeoForge" src="https://img.shields.io/badge/NeoForge_1.21.1-62B47A?style=for-the-badge&logo=minecraft&logoColor=white" height="35" /></a> &nbsp;
<a href="https://7daystodie.com"><img alt="7 Days to Die" src="https://img.shields.io/badge/7_Days_to_Die-1B2838?style=for-the-badge&logo=steam&logoColor=white" height="35" /></a>

</div>

---

## About the Project

This project describes my **home server as code** with **Ansible**: every service runs in a **Docker container** declared in a role, so the server can be **rebuilt from scratch with a single command**.

The main goal is to host my **game servers** (Minecraft NeoForge and 7 Days to Die) at home and decommission my old VPS.

Ansible runs **from my Mac** over SSH: it installs Docker, deploys one **Docker Compose** project per service and the management tools. Game data (worlds, mods, saves) lives in **Docker volumes**, is imported by hand and is never touched by Ansible.

---

## Features

* ✅ **Common base** for every server: essential packages, timezone, `fail2ban`, automatic security updates, static IP on the home network
* ✅ **Docker Engine** and **Docker Compose** from the official Docker repository, with log rotation
* ✅ **Dozzle** to follow the logs of every container live and start / stop them (`http://<server>:8080`, local network only)
* ✅ **PostgreSQL 17** with mandatory TLS and `scram-sha-256` passwords; the superuser password is generated on the server, never stored in the repository
* ✅ **HAProxy** as the Internet entry point:
  * `psql.rudydavid.fr:5432` (TCP) is forwarded to PostgreSQL, with an optional source IP allowlist
  * HTTPS on port `443` is routed by domain name (`foodtracking.rudydavid.fr` → Food Tracking, `status.rudydavid.fr` → Uptime Kuma) and only accepts **Cloudflare** IP ranges
* ✅ **Food Tracking** web app (`foodtracking.rudydavid.fr`): Node image built on the server from the `WEB-FoodTraking` repo, with its own PostgreSQL role and database
* ✅ **WishList** web container (`wishlist.rudydavid.fr`): nginx serving the files uploaded to `/opt/homelab/wishlist/html`
* ✅ **Uptime Kuma** to monitor every service (`status.rudydavid.fr`), data in the `uptime-kuma-data` volume
* ✅ **AdGuard Home** network-wide ad blocker (DNS on port `53`, local network only, encrypted DNS-over-HTTPS upstreams; web UI on `http://<server>:8082`); the admin password is generated on the server
* ✅ **Minecraft NeoForge 1.21.1** in the `itzg/minecraft-server` container, data in the `minecraft-data` volume
* ✅ **7 Days to Die** in a custom SteamCMD image, game, saves and config in the `7dtd-server`, `7dtd-saves` and `7dtd-config` volumes
* ✅ **Game servers start only on demand**: containers are created but not started at boot, start them from Dozzle or with `docker start`
* ✅ **Safe restarts**: a running server is recreated only if its configuration changed, and saves its world on stop
* ✅ **Idempotent** playbooks: a second run reports `changed=0`
* ✅ **Game data stays yours**: worlds, mods and saves are never overwritten

---

## Project Structure

```text
ANSIBLE-HomeLab/
├── ansible.cfg            # Inventory and roles paths
├── inventories/prod/      # Servers, groups and their variables
├── requirements.yml       # Ansible collections (community.docker, community.general)
├── playbooks/             # site.yml (everything), common, docker, dozzle, postgresql, haproxy, food_tracker, uptime_kuma, minecraft, seven_days
└── roles/
    ├── common/            # Base packages, timezone, static IP
    ├── docker/            # Docker Engine, Compose plugin, daemon settings
    ├── dozzle/            # Dozzle container (live logs, start / stop)
    ├── postgresql/        # PostgreSQL container, TLS certificate, pg_hba.conf
    ├── food_tracker/      # Food Tracking app (code copy, database, image build)
    ├── adguard_home/      # AdGuard Home container (DNS ad blocker)
    ├── wishlist/          # WishList web container (nginx, static files)
    ├── uptime_kuma/       # Uptime Kuma container (monitoring and status pages)
    ├── haproxy/           # HAProxy container (PostgreSQL TCP + HTTPS sites behind Cloudflare)
    ├── minecraft/         # NeoForge container (itzg/minecraft-server)
    └── seven_days/        # 7 Days to Die image (Dockerfile + SteamCMD), container
```

---

## Installation

### Requirements

* **Ansible** and **ansible-lint** on the control machine
* **Key-based SSH access** to the server
* A **Debian 13** server with a `sudo` user

### Setup

```bash
git clone https://github.com/Rudze/ANSIBLE-HomeLab
cd ANSIBLE-HomeLab
ansible-galaxy collection install -r requirements.yml
ansible-playbook playbooks/site.yml --check --diff   # dry run
ansible-playbook playbooks/site.yml                  # deploy
```

Then import the game data by hand into the volumes (`/var/lib/docker/volumes/<volume>/_data`, files belong to UID `1000`) and start a server from Dozzle or with Docker:

```bash
docker start minecraft                      # or 7dtd
docker logs -f minecraft                    # follow the logs
docker exec -it minecraft rcon-cli          # Minecraft console
docker stop minecraft                       # saves the world and stops
cd /opt/homelab/7dtd && docker compose run --rm 7dtd update   # update 7 Days to Die with SteamCMD
```

### Web sites from the Internet

* DNS: a **proxied** (orange cloud) record per site, e.g. `foodtracking.rudydavid.fr`
* Cloudflare SSL/TLS mode: **Full** (HAProxy presents a self-signed certificate)
* Router: forward TCP port `443` to the server
* Add a site: append it to `haproxy_sites` (`name`, `host`, `backend`, `ssl`, optional `enabled: false` to keep it unpublished) and attach its container to the `homelab` network

### Publish the Food Tracking app

The role copies the code from `~/Documents/Développements/WEB/WEB-FoodTraking` (variable `food_tracker_src`), creates the `foodtracking` role and database (password generated on the server in `/opt/homelab/food-tracker/secrets/db_password`), then rebuilds the image when the code changed:

```bash
ansible-playbook playbooks/food_tracker.yml
```

Optional: to send foods created in the app to Open Food Facts, put the OFF account in `/opt/homelab/food-tracker/secrets/off.env` on the server (`OFF_USER=...` and `OFF_PASSWORD=...`, mode `600`), then run the playbook again.

### PostgreSQL from the Internet

* DNS: an `A` record `psql.rudydavid.fr` pointing to the public IP, **DNS only** (no Cloudflare proxy)
* Router: forward TCP port `5432` to the server
* Password: `sudo cat /opt/homelab/postgres/secrets/postgres_password` on the server
* Connect: `psql "host=psql.rudydavid.fr user=postgres sslmode=require"`

---

## Roadmap

* 🔥 Firewall (`ufw`) in the common role
* 💾 Nightly game backups with a systemd timer
* 🔐 Secrets stored in Ansible Vault

---

## Contact

If you have any questions, feel free to reach out at contact@rudydavid.fr

---

### Show Your Support

Give a ⭐ if you like this project!
