# Active Directory Home Lab

I built a small company network on my MacBook to practice the work a help desk does every day: user accounts, password resets and lockouts, security groups, Group Policy, shared folder permissions, and tickets. Everything runs as virtual machines in UTM.

## The lab

| Machine | Role | OS | IP |
|---|---|---|---|
| dc1 | Domain controller and DNS server | Ubuntu Server 26.04 with Samba AD | 192.168.64.250 (static) |
| client1 | Domain-joined Windows PC with the admin tools. Also holds the shared folders | Windows 11 Pro (ARM) | Automatic (DHCP), uses dc1 for DNS |
| helpdesk1 | Ticketing system (osTicket) | Ubuntu Server 24.04 | 192.168.64.251 (static) |

The domain is `labcorp.internal`. The company is a made-up 12-person business with HR, Sales, and Finance departments.

## Why Samba instead of Windows Server

My MacBook has an Apple Silicon chip, which uses ARM architecture. Windows Server doesn't have an official ARM version, so it can't run as a VM on this Mac. Windows 11 does have an ARM version, which is what client1 runs.

For the domain controller I used Samba, open-source software that runs on Linux and acts as an Active Directory domain controller. Windows treats it like a normal AD domain: client1 joins it the usual way, and I managed everything from client1 with the standard Microsoft tools:

- **ADUC** (Active Directory Users and Computers) for users, groups, and OUs
- **GPMC** (Group Policy Management) for Group Policy
- **DNS Manager** for DNS records

## What I did

- Created users, security groups, and OUs (organizational units), including a [Bash script](scripts/create-users.sh) that adds users in bulk from a CSV file
- Worked password resets, account lockouts, new hires, department transfers, and offboarding
- Set up department folders that only that department's security group can open
- Made three Group Policies: a mapped S: drive for all staff, a Control Panel block for non-admin staff, and a logon banner on the workstation
- Built an osTicket help desk and worked 8 tickets from open to closed, with notes on each

## Sections

1. Build the server VM
2. Prepare the server
3. Promote to domain controller
4. Build the Windows client
5. Join the domain and install admin tools
6. Build the company structure
7. Everyday help desk tasks
8. File shares and Group Policy
9. Ticketing system

## Things that broke

The problems I ran into and fixed are written up in [troubleshooting.md](docs/troubleshooting.md), with the exact error, what I checked, and the fix.
