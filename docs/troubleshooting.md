# Troubleshooting

Every problem I ran into while building the lab, in the order it happened: what I saw, what I checked, what caused it, and how I fixed it.

## 1. The server VM never got an IP address (Section 01)

- **What I saw:** The Ubuntu installer's network screen only showed an IPv6 address, and the only option was "Continue without network."
- **What I checked:** Whether my VPN was on, and UTM's Local Network permission on the Mac.
- **Cause:** My VPN was blocking the Mac's DHCP service from handing the VM an address.
- **Fix:** Quit the VPN completely (not just paused). DHCP still failed until I restarted the Mac. I also switched to setting the server's IP by hand in the installer.
- **Lesson:** VPN fully off before every session.

## 2. The server's clock was two days behind (Section 02)

- **What I saw:** `timedatectl` showed the wrong date, and the clock wasn't syncing.
- **Cause:** The time servers couldn't be reached while the VPN was on, so the clock never got corrected.
- **Fix:** VPN off, then `sudo chronyc makestep` to jump the clock to the right time, and set chrony to always correct big jumps.
- **Why it matters:** Active Directory uses Kerberos, which rejects sign-ins if clocks are more than 5 minutes apart.

## 3. The Windows client couldn't find the domain (Section 05)

- **What I saw:** The domain join failed. `nslookup labcorp.internal` was asking an IPv6 (fe80) address instead of dc1.
- **Cause:** Windows prefers IPv6, so it was skipping dc1 (192.168.64.250) for DNS, and only dc1 knows where the domain is.
- **Fix:** Turned off IPv6 on client1's network adapter, ran `ipconfig /flushdns`, and the join worked.

## 4. Samba crashed when the server booted (Section 08)

- **What I saw:** Opening ADUC on client1 gave "Naming information cannot be located... The server is not operational." I could still sign in to Windows, because it uses saved (cached) credentials when it can't reach the domain controller.
- **What I checked:** SSH into dc1 worked, so the network was fine. `sudo systemctl status samba-ad-dc` showed the service had failed. The log said "kdc_add_socket: Failed to bind to fd62:...:88 UDP" and "kdc failed to setup interfaces."
- **Cause:** At startup, Samba tried to use dc1's IPv6 address before it was ready, couldn't open the Kerberos port (88) on it, and shut down.
- **Fix:** Restarted the service, then in `/etc/samba/smb.conf` added `interfaces = lo 192.168.64.250` and `bind interfaces only = yes` so Samba only uses the IPv4 address. It came up clean on the next boot.

## 5. The S: drive showed up as Z: (Section 08)

- **What I saw:** The Group Policy drive map created "Network Drive (Z:)" with no label.
- **Cause:** The Drive Letter setting was left on "Use first available," which starts at Z.
- **Fix:** Changed it to "Use: S" with the label "Departments." The old Z: still showed in File Explorer, but `net use` showed it wasn't a real connection, and it cleared after signing out.
- **Lesson:** File Explorer shows what it thinks is connected. `net use` shows what actually is.

## 6. The new ticketing server wasn't reachable (Section 09)

- **What I saw:** SSH to helpdesk1 hung, ping timed out, and the serial console was blank.
- **What I checked:** `arp -a` on my Mac showed helpdesk1 on an automatic address (.12) instead of .251, so the static IP never saved. I also pinged dc1 to confirm the Mac and network were fine.
- **Cause:** I hadn't found the static IP fields on the installer's network screen, and the first boot after the install hung.
- **Fix:** Reinstalled with the address set under enp0s1 > Edit IPv4 > Manual, then force-restarted the VM after the install. That fixed it both times.

## 7. My server's PHP was too new for osTicket (Section 09)

- **What I saw:** `php -v` showed PHP 8.5. osTicket 1.18 only supports PHP 8.2 to 8.4.
- **What I checked:** The latest osTicket release (still 1.18.4), my Ubuntu version (26.04), and whether I could install PHP 8.4 from another package source. `apt install php8.4` returned "Unable to locate package."
- **Cause:** Ubuntu 26.04 ships PHP 8.5, and no 8.4 build was available for it.
- **Fix:** Rebuilt helpdesk1 on Ubuntu 24.04 LTS, which ships PHP 8.3.
- **Lesson:** Check the app's requirements against the OS version before building the server.
