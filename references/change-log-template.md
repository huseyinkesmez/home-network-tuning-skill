# Change log template

Claude keeps this file at `~/home-network-changes.md` (outside any git repo) and updates it **before and after** every router change. You can read it yourself, and undo any entry by hand using the "old value" column, even without Claude.

Status values:

- `pending`: written down, not saved in the router yet
- `active`: saved, not measured yet
- `kept`: measured, it helped, it stays
- `rolled back`: restored to the old value (or the created item was removed)

Never write passwords here. Write `set by user (not recorded)` instead.

---

## Template (copy this)

```markdown
# Home network changes

Router: <brand model, firmware>
Panel: http://<gateway-ip>/
Config backup: <yes, saved by user on YYYY-MM-DD / not available / declined>

## Baseline (before any change)
- Date: YYYY-MM-DD HH:MM
- Speed: <down> / <up> Mbps
- Latency under load: <down> / <up>
- DNS lookup (router / ISP / public): <ms>
- Wi-Fi: <band>, channel <n>, width <MHz>, signal <dBm>

## Changes

### #1 — <short title>
- When: YYYY-MM-DD HH:MM
- Menu: <exact path in the panel>
- Setting: <field name>
- Old value: <exact value as shown>
- New value: <exact value>
- Why: <reason>
- Before → after: <metric> → <metric>
- Status: pending | active | kept | rolled back (YYYY-MM-DD)
```

---

## Example (real session, ZTE H3600P, personal details removed)

```markdown
# Home network changes

Router: ZTE H3600P V9.0 (Türk Telekom firmware)
Panel: http://192.168.1.1/
Config backup: not taken

## Baseline (before any change)
- Date: 2026-11-30 10:40
- Speed: 40 / 18 Mbps (other devices busy; quiet re-test: ~100 / 28)
- Latency under load: 1.3 s / 4.2 s
- DNS: router forwards to ISP
- Wi-Fi: 5 GHz, channel 40, 80 MHz, −39 dBm

## Changes

### #1 — Public DNS for LAN clients
- Menu: Local Network → LAN → LAN Group → Default Group
- Setting: Primary DNS / Secondary DNS
- Old value: 192.168.1.1 / 0.0.0.0
- New value: 1.1.1.1 / 8.8.8.8
- Why: popular tip, try faster lookups
- Before → after: lookups ~6 ms (ISP) → ~47 ms (Cloudflare)
- Status: rolled back (2026-12-03)

### #2 — Upload traffic shaping rule
- Menu: WAN → QoS → Traffic Shaping
- Setting: new rule "upload_limit" on WAN_ETH
- Old value: (no rule)
- New value: On, 16 000 000 bps, later 25 000 000 bps
- Why: reduce latency while uploading
- Before → after: upload 28 → 23 Mbps, latency under upload 2.1 s → 2.0 s
- Status: rolled back (2026-11-30): rule deleted

### #3 — QoS master switch
- Menu: WAN → QoS → QoS Global Configuration
- Setting: QoS switch
- Old value: Off
- New value: On
- Why: the rule in #2 does nothing while this is off
- Status: rolled back (2026-11-30): switched Off before deleting #2

### #4 — Dedicated 5 GHz network for the TV
- Menu: Local Network → WLAN → Wireless Network Settings → SSID6 (5GHz)
- Setting: SSID6 enabled, name, WPA2-PSK / AES, password
- Old value: Off, name "SSID6"
- New value: On, "<Home>_TV", WPA2-PSK / AES, password set by user (not recorded)
- Why: TV hopping between bands and dropping Wi-Fi
- Before → after: confirmed On after panel reload; TV drops to be watched for a few days
- Status: kept
```
