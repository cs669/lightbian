# Lightbian

A bare minimum Debian 13 system for casting from a laptop or mini PC.  One browser, one way to cast (Chromium's Cast button), a locked down firewall, and almost nothing running in the background.  If something turns out to be needed, add it later.

It boots from a USB stick and copies itself into RAM when there's enough memory, so you can pull the stick.  There's also an installer that puts it on the drive with full disk encryption.

## What runs

At boot, only these start:

| Service | Why |
|---|---|
| NetworkManager + iwd | Wi‑Fi and wired networking. wpa_supplicant isn't installed. |
| nftables | Loads the firewall once and exits |
| AppArmor | Loads profiles once and exits |
| apt timers | Daily security updates |
| systemd basics | journald, udev, logind, timesyncd (clock has to be right for HTTPS) |

After you log in: IceWM and its taskbar, the network tray icon, PipeWire for sound, and a polkit agent so the installer can ask for your password.

There's no login screen, no Bluetooth, no Avahi, no printing, no SSH server, no file indexer, and no VPN daemon running unless you start one.

## What's installed

| Area | What you get |
|---|---|
| Desktop | IceWM with its own taskbar. Left click the desktop (or the start button) for the app menu, right click for open windows. Display has screen resolution and text size. |
| Browser | Chromium only, since it can cast a tab or the whole screen to a Chromecast |
| Casting | Chromium's Cast button, for a tab, a video, or the whole screen |
| VPN | Tailscale for your Headscale server (off until you start it). Mullvad and Proton through their WireGuard configs in NetworkManager. |
| Encryption | LUKS2 with argon2id on install, encrypted swap file |
| Hardening | Firewall that blocks everything incoming except Chromecast discovery on your home network and Tailscale, AppArmor, kernel hardening flags, `lockdown=integrity`, `debugfs=off`, no core dumps |

## Kernel

It's Debian's normal kernel, not a custom one.  A hand-trimmed kernel would lose Debian's security updates, which is a bad trade.  Instead, `/etc/modprobe.d/lightbian-blacklist.conf` stops features you don't need from ever loading: Bluetooth, FireWire, old network protocols, and filesystems you won't mount.  Delete a line there to turn one back on.

The webcam and mic are left on so video calls in the browser still work.

## Building

You need a Debian 13 machine (a VM is fine) with about 15 GB free.

```sh
sudo apt install live-build curl gnupg
sudo ./build.sh amd64     # or arm64
```

The ISO lands in `out/`.  Write it to a USB stick with `dd`, Rufus or balenaEtcher.  The first build prints the Tailscale signing key fingerprint.  Check it against tailscale.com.

Build arm64 on an ARM machine if you can.  On x86 it works but needs `qemu-user-static` and `binfmt-support` and it's slow.  The arm64 ISO boots on UEFI ARM machines.  A Raspberry Pi needs UEFI firmware first.

`.github/workflows/build.yml` builds both ISOs from the Actions tab or when you push a tag like `v0.1`.  The ARM runner is free on public repos only.

## Using it

**Casting a tab or screen.**  Open Chromium, click the three dot menu, then **Cast**.

**RAM copy.**  It copies itself to RAM if that still leaves 2 GiB free.  Otherwise it runs from the stick.  Press `e` at the boot menu and delete `toram` to skip it once.

**Installing.**  Left click the desktop, **Install to disk**, and tick **Encrypt system**.  You'll get a plain 1 GiB `/boot` (GRUB can't unlock argon2id) and everything else is LUKS2.

**Tailscale with Headscale.**

```sh
sudo systemctl enable --now tailscaled
sudo tailscale up --login-server https://your-headscale-domain
```

**Mullvad or Proton.**  Download a WireGuard config from your account page, then:

```sh
nmcli connection import type wireguard file mullvad-us1.conf
```

It shows up in the network tray icon after that.  Turn on local network access in the config (Mullvad's site has a checkbox for it) or casting stops while the VPN is up.

**Volume.**  Volume keys aren't wired up yet.  Use `wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+` in a terminal.

## Easy things to add back later

| Want | Add to a package list |
|---|---|
| Miracast | `gnome-network-displays wpasupplicant`, and remove `10-iwd.conf` |
| AirPlay to this box | `uxplay avahi-daemon`, and open its ports in the firewall |
| Local video player | `mpv` |
| `catt` (cast a URL or file from the terminal) | Not in Debian. `sudo apt install pipx` then `pipx install catt` |
| Bluetooth | `bluez blueman`, and delete the Bluetooth lines in the blacklist |
| Mullvad or Proton app | Their apt repos, see git history |

## Layout

```
auto/config                  live-build options (arch, boot flags, image name)
build.sh                     builds one arch in build/<arch>/
scripts/fetch-keys.sh        downloads the Tailscale signing key
config/package-lists/        what gets installed
config/hooks/normal/         RAM headroom patch, Tailscale install, service setup
config/includes.chroot/      firewall, sysctl, module blacklist, IceWM, NetworkManager, installer
```

## Not tested yet

None of this has been built yet.  Do the first build in a VM and check:

1. The package list resolves on both arches.  Recommends are off, so something small might be missing.
2. The desktop starts on its own after the autologin on tty1.
3. The installer encrypts `/` and leaves `/boot` plain.
4. Chromium finds your Chromecast through the firewall.
