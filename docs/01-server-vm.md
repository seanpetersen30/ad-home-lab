# 01: Build the server VM

I created an Ubuntu Server virtual machine called dc1. It later becomes the domain controller in Section 03.

## Settings

| Setting | Value |
|---|---|
| Hypervisor | UTM on a MacBook Pro (M3 Pro) |
| Mode | Virtualize |
| OS | Ubuntu Server 26.04 LTS (ARM64) |
| Memory / CPU / Disk | 2 GB / 2 cores / 25 GB |
| Network | Shared Network (192.168.64.0/24) |
| IP address | 192.168.64.250 (static) |
| Gateway and DNS | 192.168.64.1 (the Mac) |

## Why these choices

- **Virtualize instead of Emulate:** the M3 Pro chip and Ubuntu ARM64 use the same architecture, so the VM runs directly on the chip. Emulating would translate every instruction and run much slower.
- **Static IP:** every other machine in the lab needs to find the server, so its address can't change. I set it by hand on the installer's network screen.
- **Shared Network:** puts the VM on a private network with my Mac, so I can reach it from the Mac and it can reach the internet through the Mac.

## Working over SSH

After the install, I did all the server work from my Mac's Terminal over SSH instead of the VM window:

    ping -c 4 192.168.64.250
    ssh sean@192.168.64.250
    sudo apt update && sudo apt full-upgrade -y

## What went wrong

The first attempt never got an IP address because my VPN was blocking it. Details are in [troubleshooting.md](troubleshooting.md) (#1).
