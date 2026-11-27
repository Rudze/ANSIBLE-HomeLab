<h2 align="center">
  Ansible HomeLab
</h2>

---

<div align="center">
  <img alt="Ansible" src="https://upload.wikimedia.org/wikipedia/commons/2/24/Ansible_logo.svg" width="120" />
</div>

<br/>

<div align="center">

[![forthebadge](https://forthebadge.com/images/badges/built-with-love.svg)](https://forthebadge.com) &nbsp;
[![Ansible](https://img.shields.io/badge/Ansible-EE0000?style=for-the-badge&logo=ansible&logoColor=white)](https://www.ansible.com) &nbsp;
[![Debian](https://img.shields.io/badge/Debian_13-A81D33?style=for-the-badge&logo=debian&logoColor=white)](https://www.debian.org)

</div>

---

## About the Project

This project describes my **home server as code** with **Ansible**. Every service (packages, users, configuration, systemd units) is declared in roles, so the server can be **rebuilt from scratch with a single command**.

Ansible runs **from my Mac** over SSH: nothing has to be installed on the server except SSH and Python, which Debian already ships.

The first goal is to migrate the **Minecraft NeoForge server** from an OVH VPS to the home server, then decommission the VPS.

---

## Features

* ✅ **Common base** for every server: essential packages, timezone, `fail2ban`, automatic security updates
* ✅ **Ready-to-use Minecraft NeoForge 1.21.1 environment**: Java, dedicated user, folders, NeoForge runtime and **systemd** service (no Docker)
* ✅ **`mc` management tool**: start, stop, logs, console commands, world backups
* ✅ **Server console** through a FIFO socket, without `screen` or `tmux`
* ✅ **Idempotent** playbooks: a second run reports `changed=0`
* ✅ **Safe restarts**: the server restarts only if it is already running and something changed
* ✅ **Server data stays yours**: world, mods and configs are imported by hand, Ansible never touches them

---

## Project Structure

```text
Ansible-HomeLab/
├── ansible.cfg
├── inventories/prod/      # Servers, groups and their variables
├── playbooks/             # site.yml, common.yml, minecraft.yml
└── roles/
    ├── common/            # Base packages and timezone
    └── minecraft/         # Java, NeoForge runtime, systemd units, mc tool
```

---

## Installation

### Requirements

* **Ansible** on the control machine
* **Key-based SSH access** to the server
* A **Debian 13** server with a `sudo` user

### Deploy

```bash
git clone https://github.com/Rudze/Ansible-HomeLab
cd Ansible-HomeLab
ansible-playbook playbooks/site.yml --check --diff   # dry run
ansible-playbook playbooks/site.yml                  # deploy
```

---

## Roadmap

* 🔥 Firewall (`ufw`) in the common role
* 💾 Nightly world backups with a systemd timer
* 🔐 Secrets stored in Ansible Vault
* 🌐 `haproxy` role

---

## Contact

If you have any questions, feel free to reach out at contact@rudydavid.fr

---

### Show Your Support

Give a ⭐ if you like this project!