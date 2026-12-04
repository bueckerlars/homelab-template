# Principles

The ideas behind this template. Change the implementation freely; think twice before dropping one of these.

## Goals

In this order: **secure**, **easy to work with**, **little maintenance**, **low power use**. When two solutions both work, pick the one with fewer moving parts.

## Simplicity

| Principle                               | Why                                                                      |
| --------------------------------------- | ------------------------------------------------------------------------ |
| Docker Compose, no Kubernetes           | A home does not need a scheduler; upkeep costs more than it gives        |
| No hypervisor cluster                   | Quorum and shared storage add failure modes; restore from backup instead |
| No VLANs until there is a concrete need | Segmentation that nobody understands gets bypassed                       |
| Use the hardware you have               | Buy only to close a real gap                                             |
| No dedicated test machine               | A test VM that runs on demand is enough                                  |
| Add things when needed, not "for later" | Unused services still need updates                                       |

## Everything as code

- The repository is the single source of truth. Change the repository, then deploy; do not edit on the server.
- Running a playbook twice changes nothing the second time.
- The repository describes the target state only. No history, migration notes or leftovers of old setups.
- One service, one folder. Differences between hosts live in `host_vars`, not in copies of files.
- Document so that you need to remember nothing: every manual step is written down where you will look for it.
- Hooks check every commit, and CI runs the same checks.

## Security

- **Internal by default.** Public is an explicit label per route.
- Public services are those that users need from outside, and each has its own strong login. Admin interfaces stay internal; reach them through the VPN.
- No port forwarding on the router: a tunnel connects outwards.
- Secrets are encrypted before they enter Git. The vault password lives outside the lab.
- SSH with keys only.
- Workloads that execute untrusted or generated code (AI agents, CI runners) get their own VM, may use only what they need, and cannot reach the rest of the LAN.
- A test system cannot reach production and never gets a public tunnel.
- Single sign-on is convenient, but every admin tool keeps a local break-glass account.

## Maintenance

- Pin every image version. Updates arrive as pull requests (Renovate), not by surprise (no auto-pulling updaters).
- Patch and digest updates may merge themselves when checks pass; databases, password manager and identity provider are reviewed by hand.
- Operating systems install security updates automatically.
- Each app has its own database and cache, so it can be upgraded, moved and restored alone.

## Power

- Prefer small, passively cooled machines for the always-on part.
- Big machines run only when needed.
- Give VMs the memory they actually use, with some headroom.

## Data and recovery

- Databases and app state on local disks; bulk data (media, documents, photos) on the NAS.
- A snapshot on the same device is not a backup. Keep one copy off site.
- A backup you have never restored is a guess.
- Hosts are replaceable: reinstall, deploy, restore data.

## Smart home

- Home Assistant runs in its own VM and does not depend on the application stack.
- Prefer network-attached radio coordinators (for example Zigbee over Ethernet), so the smart home is not tied to one machine's USB port.
- Local control first; cloud features are optional.

## DNS

- DNS is the service everything else depends on. If it matters to your household, run two on separate hardware behind one virtual IP, and hand out only that address.
