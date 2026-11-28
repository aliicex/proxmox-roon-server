# Roon Server for Proxmox VE

Automated LXC container deployment for **Roon Server** on Proxmox VE, powered by the [community-scripts](https://community-scripts.org) framework.

## Features
- **Lightweight Debian 13 LXC:** Runs natively without heavy VM overhead or manual USB/BIOS workarounds.
- **Pre-installed Codecs:** Includes `ffmpeg` out of the box for AAC, ALAC, and MP3 playback.
- **NAS Share Ready:** Includes `cifs-utils` for mounting SMB network music shares.
- **Self-Updating:** Roon Server updates automatically via your Roon Remote app, and running `update` inside the container updates Debian and system codecs.

## Installation
Run the following command in your **Proxmox VE Shell**:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/aliicex/proxmox-roon-server/main/ct/roon-server.sh)"
```

## Default Specifications
- **OS:** Debian 13 (Unprivileged LXC)
- **CPU:** 2 vCPU
- **RAM:** 2048 MB (increase to 4096+ MB for large libraries over 50,000 tracks)
- **Disk:** 8 GB
- **Data Directory:** `/var/roon`

## Post-Install Setup
1. Open the **Roon Remote** app on your computer, phone, or tablet connected to the same local network.
2. Select your new Roon Server Core and sign in with your Roon account.
3. *(Optional)* To mount a NAS music folder inside an unprivileged container, attach a bind mount (`mp0`) from your Proxmox host to `/mnt/music` inside the LXC.
