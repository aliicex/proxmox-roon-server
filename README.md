# Roon Server for Proxmox VE

This project provides a community script for Proxmox VE. It deploys a lightweight Debian 13 LXC container running **Roon Server** with `ffmpeg`, `libasound2t64`, and `libicu-dev` pre-installed so local and streaming playback work out of the box.

## Features

- **Ready out of the box:** Downloads the official Linux x64 Roon Server package, verifies system dependencies via Roon's `check.sh`, and installs `ffmpeg` so MP3, AAC, FLAC, ALAC, and DSD codecs work immediately.
- **Persistent library data:** Stores your Roon database and settings in `/var/roon` (separate from `/opt/RoonServer` application binaries).
- **Automatic updates:** Roon Server updates itself automatically through the Roon Remote app, and running `update` inside the container updates the Debian OS packages cleanly.

## Install on Proxmox

Run this command in the **Proxmox VE host shell**:

```bash
bash -c "\$(curl -fsSL https://githubusercontent.com)"
```

### Default Container Resources

- **OS:** Debian 13 (Trixie)
- **CPU:** 2 vCPU
- **RAM:** 2048 MB
- **Disk:** 8 GB
- **Type:** Unprivileged LXC

## Connect with Roon Remote

Roon Server on Linux does not include a browser web interface.

1. Open the **Roon** (or **Roon Remote**) app on a computer, phone, or tablet on the same local network/VLAN as the container.
2. Select **`roonserver`** from the server discovery list and sign in with your Roon account.
3. If you are migrating from an existing Roon Server, click **Unauthorize** next to your old server when prompted to transfer your license, and optionally click **Restore a Backup** on the welcome screen.

## Adding a NAS / SMB Music Library

Because this container is **unprivileged** by default, the Linux kernel prevents Roon's built-in **Add Network Share** option from mounting SMB/CIFS shares directly inside the container (which results in an `"Unexpected Error"`).

Instead, mount your NAS share on the Proxmox VE host and bind-mount it into the container:

1. **Mount the SMB share on your Proxmox host:**
   - Open the **Proxmox Web UI** and go to **Datacenter** > **Storage** > **Add** > **SMB/CIFS**.
   - Enter an **ID** (such as `nas-music`), your NAS **Server** IP, **Username**, **Password**, and select your **Share**. Proxmox will automatically mount it at `/mnt/pve/nas-music`.

2. **Bind-mount the folder and reboot the container:**
   Run these commands in the **Proxmox VE host shell**, replacing `<CTID>` with your Roon container's ID:

   ```bash
   pct set <CTID> -mp0 /mnt/pve/nas-music,mp=/mnt/music
   pct reboot <CTID>
   ```

   *(Optional: Append `,ro=1` to the `pct set` command to give Roon read-only access to your music files.)*

3. **Verify the mount inside the container:**
   Open the `roonserver` container shell and check that your music folders appear:

   ```bash
   ls -la /mnt/music
   ```

4. **Add the local folder in Roon Remote:**
   - Open **Roon Remote** and go to **Settings** (gear icon) > **Storage**.
   - Click **Add Folder** (do not use *Add Network Share*).
   - In the left-hand folder tree under **Folders**, expand **`/`** (or **`roonserver`**), click **`mnt`**, and select **`music`**.
   - Confirm your music subfolders appear on the right, then click **Select This Folder** (and **Save** if prompted).

## Managing the Service and Logs

Check that the Roon Server systemd service is active and running:

```bash
systemctl status roonserver
```

*(Note: Because a headless LXC container has no local sound card attached, `RAATServer` may log benign `ALSA lib ... cannot find card '0'` messages on startup before reporting `Running`.)*

Follow the Roon Server logs in real time:

```bash
journalctl -u roonserver -f
```

Press **Ctrl+C** to stop following the logs.
