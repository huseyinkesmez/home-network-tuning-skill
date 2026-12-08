---
name: home-network-tuning
description: Diagnose and tune a home internet / Wi-Fi setup through the router's web panel, measuring before and after every change, logging each change, and rolling back what doesn't help. Use when someone asks to speed up their internet, fix Wi-Fi drops, set up a smart TV / streaming box / console on Wi-Fi, create a separate network for a device, review router settings, or undo earlier router changes — in any language (e.g. "internetimi hızlandır", "TV'nin Wi-Fi'ı kopuyor", "modem ayarlarını geri al").
---

# Home network tuning

Make a home connection better **without making it worse**. Most "speed up your internet" tips are not universal: on many lines, public DNS or router QoS change nothing or make things worse. This skill works one way only:

**measure → change one thing → measure again → keep it or roll it back.**

## Ground rules (always)

1. **Measure before you change anything.** No measurement, no change.
2. **Log every change before making it**, in the change log file (see *Change log & rollback*), so it can be undone exactly, even in a later session.
3. **Ask before each router change.** Say what you will change, from what to what, and why. Wait for a yes. One "yes" covers that change only.
4. **The person types every password themselves**: the router admin password and any Wi-Fi password. Never type, guess or suggest default admin passwords. If a password becomes visible on screen, don't repeat it. Mention it if it is weak.
5. **Don't touch the main Wi-Fi network's name or password** unless asked. Changing either disconnects every device in the house.
6. **Never** factory-reset the router, update its firmware, or change WAN/PPPoE/ISP settings without an explicit request. These can take the whole home offline.
7. **Roll back** any change that doesn't measurably help, even if it "should" help.
8. **Report honestly**, including what didn't work and numbers that went the wrong way.

## Step 1 — Diagnose

Run the measurement script if a shell is available (macOS/Linux):

```bash
bash scripts/measure.sh            # router DNS + public DNS, ping, speed test
bash scripts/measure.sh <isp-dns>  # also compare the ISP's resolver
```

Also gather, by OS:

| What | macOS | Linux | Windows |
|---|---|---|---|
| Speed + latency under load | `networkQuality -s` | `speedtest` (Ookla CLI), or waveform.com/tools/bufferbloat | waveform.com/tools/bufferbloat |
| Gateway (router IP) | `route -n get default` | `ip route` | `ipconfig` |
| DNS in use | `scutil --dns \| grep nameserver` | `resolvectl status` | `ipconfig /all` |
| Wi-Fi band / channel / signal | `system_profiler SPAirPortDataType` | `iw dev <if> link` | `netsh wlan show interfaces` |

How to read it:

- **Test 2–3 times, when the house is quiet.** A low first result often means other devices are busy, not that the line is slow. Compare with the subscribed plan.
- **Signal strength:** better than −60 dBm is good, −60 to −70 dBm is OK, worse than −70 dBm is weak (move closer, change band, or add a mesh/access point).
- **Latency under load** ("Responsiveness" in `networkQuality`, or the "bufferbloat" grade): seconds rather than milliseconds means calls and games stutter while something uploads or downloads.
- **Jitter in ping** (min/max far apart) with 0% loss usually points to congestion, not a broken line.

Summarise the findings for the person in plain words before proposing anything.

## Step 2 — Open the router panel

1. Open `http://<gateway-ip>/` in a browser tool (Claude in Chrome, the built-in browser, etc.).
2. Ask the person to log in themselves. Wait.
3. Identify the router model and firmware (login page, footer, or status page). If `references/routers/<model>.md` exists, read it first: it lists menu paths and what was already tested on that router.
4. Read the current state **before** changing anything: Wi-Fi bands, channels, channel width, network names (SSIDs), DNS/DHCP, QoS. Note the original values.
5. If the panel has a **configuration backup / export** option, suggest the person download it before the first change (ask first; it is a file download). Tell them it may contain passwords, so they should keep it private and never upload or share it.

## Change log & rollback

Every change goes into a change log file on the person's computer, so any of it can be undone later, by Claude in another session or by the person by hand.

**Where:** `~/home-network-changes.md`, unless the person picks another place. Never put it inside a git repository. If the file already exists, **read it first**: it may list changes from an earlier session that are still active.

**Format:** see [`references/change-log-template.md`](references/change-log-template.md). Per change: number, date/time, router model, menu path, setting, old value, new value, reason, measurement before/after, status.

**Order, for every change:**

1. Read the current value from the panel and write the entry with status `pending`, **before** clicking save.
2. Apply the change (after the person's OK).
3. Reload the panel page and confirm the new value stuck. Set status `active`.
4. Re-measure, write the result into the entry, then set status `kept` or roll it back.

**Never write passwords into the log.** For a Wi-Fi password write `set by user (not recorded)`.

**When the person asks to undo** ("undo", "roll back", "geri al", "eski haline getir"):

| Request | What to do |
|---|---|
| Undo the last change | The newest entry with status `active` or `kept` |
| Undo #N | That entry only. Warn if a later change depends on it (e.g. a rule under a switch). |
| Undo everything | All `active` / `kept` entries, **newest first** |

For each rollback:

1. List exactly what will be restored (setting: current value → old value) and wait for a yes.
2. Restore the **old value from the log**. Don't rely on memory or the router's "defaults".
   - For something that was **created** (a new SSID, a QoS rule), roll back by disabling or deleting it, not by "restoring" a value.
   - If a switch and a rule were changed separately, restore them in reverse order (switch first, then rule).
3. Reload the panel and confirm the old value is back.
4. Re-measure, and set the entry's status to `rolled back` with the date.
5. If the panel no longer accepts the old value, or the menu moved: stop and tell the person. Never improvise a different value.

**Last resort:** restoring the configuration backup from step 2. This usually reboots the router and replaces *all* settings, so do it only on an explicit request.

At the end of a session, tell the person where the log is and that they can say "undo" at any time later.

## Step 3 — Choose fixes by symptom

| Symptom | Try first | Then |
|---|---|---|
| Smart TV / streaming box drops Wi-Fi now and then | TV energy mode (below) | Dedicated SSID for the TV; 5 GHz channel width 160 → 80 MHz |
| Device keeps hopping between 2.4 and 5 GHz | Dedicated single-band SSID for it | Turn off band steering only if the person agrees (affects all devices) |
| Slow only far from the router | Check the band: 2.4 GHz goes through walls better | Mesh / access point (hardware, just advise) |
| Calls/games stutter while someone uploads | Schedule big uploads (cloud backup) at night | QoS **only** if the router has SQM (see below) |
| Sites slow to start loading | Compare DNS resolvers with `measure.sh` over a few runs | Switch only if a resolver is **consistently** faster |
| 2.4 GHz unstable | Fixed channel 1, 6 or 11, width 20 MHz | — |

### Smart TV setup (the common case)

**On the TV:** look for an energy/power saving or "Eco" mode. It often turns Wi-Fi off when the TV idles, and that looks like random drops. Set it to Standard/Optimized. If there is a "network standby", "wake on Wi-Fi/LAN" or "quick start" option, turn it on. Menu names differ by brand, so ask the person to read out what they see instead of guessing exact paths. Also suggest a power cycle (unplug for 1 min) and checking for a system update.

**On the router — a dedicated SSID for the TV:**

1. Pick the band. Same room or one wall away → **5 GHz** (faster, less interference). Several walls → **2.4 GHz** (more stable; still enough for 4K at ~25 Mbps).
2. Most routers have extra/guest SSID slots per band. Use a free slot on the chosen band. **Don't** reconfigure the main SSID.
   - Avoid "guest" mode if it isolates clients. Phones then can't cast to the TV.
3. Name it e.g. `<Home>_TV`. Security WPA2-PSK (or WPA2/WPA3 mixed), AES.
4. Fill in everything except the password, then stop. The person types the password and clicks the save button **of that SSID's own block** (many panels have one per block).
5. Verify: reload the panel and confirm the SSID shows as enabled.
6. On the TV: join the new network, then **forget** the old one so it doesn't switch back.

### DNS

Don't switch DNS just because it is a popular tip. The ISP's resolver (or the router's cache) is often as fast as public DNS or faster, and it points to nearby CDN servers. Run `measure.sh` a few times. Change the DHCP/LAN DNS only when a public resolver is consistently and clearly faster. Then re-measure.

### QoS / bufferbloat

Plain rate limiting ("traffic shaping", "bandwidth control") often just moves the queue into the router and costs speed. It only helps if the router has **SQM** — names like "Smart Queue", "fq_codel", "CAKE", "Adaptive QoS" (some brands). If it does: set the limits to ~90% of the measured line speed, re-test latency under load, and keep the change only if it clearly improves. If it doesn't: advise an SQM-capable router (e.g. OpenWrt) behind the ISP box, or scheduling big uploads.

## Step 4 — Verify and report

1. Re-run the same measurements as Step 1. For Wi-Fi changes, the device may need to reconnect (toggle Wi-Fi) first.
2. Show a before/after table.
3. Roll back anything that didn't clearly help, following *Change log & rollback*.
4. Finish with:
   - what was changed and is still in place, with how to undo each one
   - what was tried and rolled back
   - what is left for the person to do (TV menu steps, forgetting the old network, etc.)
   - where the change log is, and that saying "undo" later will restore it

Close any browser tabs you opened.

## Contributing router notes

When you learn the menu paths or test results for a router model, they can be added as `references/routers/<model>.md`. Use [`references/routers/zte-h3600p.md`](references/routers/zte-h3600p.md) as the example. Never include MAC addresses, network names, public IPs, device lists or passwords.
