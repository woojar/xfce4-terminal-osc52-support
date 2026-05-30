# xfce4-terminal OSC 52 Support

Enable [OSC 52](https://terminalguide.namepad.de/seq/osc-52/) clipboard support for xfce4-terminal on Arch Linux.

This repo patches **VTE** (the underlying terminal widget library) and **xfce4-terminal** to support the `OSC 52` escape sequence for writing to the system clipboard.

## Files

- `vte/`: Git submodule for VTE (pinned to `0.84.0`).
- `xfce4-terminal/`: Git submodule for xfce4-terminal (pinned to `master`).
- `vte-osc52.patch`: Patch for VTE to add the `write-clipboard` signal.
- `xfce4-terminal-osc52.patch`: Patch for xfce4-terminal to add UI toggles and handle the signal.
- `install-osc52.sh`: Automated build and install script.

## Usage

### 1. Clone with Submodules
```bash
git clone --recurse-submodules https://github.com/<your-user>/xfce4-terminal-osc52.git
cd xfce4-terminal-osc52
```

### 2. Install
Run the install script. It will compile and install the patched versions of VTE and xfce4-terminal.
```bash
sudo bash install-osc52.sh
```

### 3. Enable OSC 52
Open **xfce4-terminal** -> **Edit -> Preferences -> General -> Clipboard**.
Check **"Allow clipboard write access (OSC 52)"**.

### 4. Test
Run this in the terminal:
```bash
printf '\033]52;c;%s\033\\' "$(echo -n 'OSC52 works!' | base64)"
```
Then paste to verify.

## Updating
When updating, pacman might try to overwrite the patched packages. The script adds `IgnorePkg = vte3 xfce4-terminal` to `/etc/pacman.conf` to prevent this. To update these packages in the future, you will need to remove that line, update your system, and re-run this script.
