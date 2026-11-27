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
<a href="https://www.debian.org"><img alt="Debian" src="https://img.shields.io/badge/Debian_13-A81D33?style=for-the-badge&logo=debian&logoColor=white" height="35" /></a> &nbsp;
<a href="https://neoforged.net"><img alt="Minecraft NeoForge" src="https://img.shields.io/badge/NeoForge_1.21.1-62B47A?style=for-the-badge&logo=minecraft&logoColor=white" height="35" /></a> &nbsp;
<a href="https://7daystodie.com"><img alt="7 Days to Die" src="https://img.shields.io/badge/7_Days_to_Die-1B2838?style=for-the-badge&logo=steam&logoColor=white" height="35" /></a>

</div>

---

## About the Project

This project describes my **home server as code** with **Ansible**: every service is declared in a role, so the server can be **rebuilt from scratch with a single command**.

The main goal is to host my **game servers** (Minecraft NeoForge and 7 Days to Die) at home and decommission my old VPS.

Ansible runs **from my Mac** over SSH and only prepares the **environment and tools**: game data (worlds, mods, saves) is imported by hand and never touched by Ansible.

---

## Features

* ✅ **Common base** for every server: essential packages, timezone, `fail2ban`, automatic security updates, static IP on the home network
* ✅ **Minecraft NeoForge 1.21.1** environment: Java 21, dedicated user, NeoForge runtime and **systemd** service
* ✅ **7 Days to Die** dedicated server installed and updated through **SteamCMD**
* ✅ **Management tools** on the server: `mc` and `7dtd` (start, stop, logs, backups, console, updates)
* ✅ **Game servers start only on demand**: no automatic start at boot
* ✅ **Safe restarts**: a server restarts only if it is already running and its configuration changed
* ✅ **Idempotent** playbooks: a second run reports `changed=0`
* ✅ **Game data stays yours**: worlds, mods and saves are never overwritten

---

## Project Structure

```text
ANSIBLE-HomeLab/
├── ansible.cfg            # Inventory and roles paths
├── inventories/prod/      # Servers, groups and their variables
├── playbooks/             # site.yml (everything), common.yml, minecraft.yml, seven_days.yml
└── roles/
    ├── common/            # Base packages, timezone, static IP
    ├── minecraft/         # Java, NeoForge, systemd units, mc tool
    └── seven_days/        # SteamCMD, 7 Days to Die server, systemd unit, 7dtd tool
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
ansible-playbook playbooks/site.yml --check --diff   # dry run
ansible-playbook playbooks/site.yml                  # deploy
```

Then import the game data by hand and start a server with `mc start` or `7dtd start`.

---

## Roadmap

* 🔥 Firewall (`ufw`) in the common role
* 💾 Nightly game backups with a systemd timer
* 🔐 Secrets stored in Ansible Vault
* 🌐 `haproxy` role

---

## Contact

If you have any questions, feel free to reach out at contact@rudydavid.fr

---

### Show Your Support

Give a ⭐ if you like this project!
