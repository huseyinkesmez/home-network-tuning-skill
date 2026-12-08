# home-network-tuning — a Claude skill

**[English](#english) · [Türkçe](#türkçe)**

---

## English

A skill that lets Claude tune your home internet and Wi-Fi **safely**. Claude measures first, opens your router's panel in the browser, proposes one change at a time, and asks before each one. After every change it measures again and rolls back whatever didn't help.

It is built for questions like:

- "My smart TV keeps dropping Wi-Fi"
- "Set up a separate network for my TV / console"
- "Make my internet faster"
- "Check my router settings"

### How to use

**Option 1: just give Claude the link.** In Claude Code or the Claude desktop app, with a browser tool available (Claude in Chrome or the built-in browser), say:

> Read https://github.com/huseyinkesmez/home-network-tuning-skill and follow its SKILL.md to set up my TV on Wi-Fi.

**Option 2: install it as a skill**, so Claude picks it up by itself next time:

```bash
git clone https://github.com/huseyinkesmez/home-network-tuning-skill ~/.claude/skills/home-network-tuning
```

### What it does

1. **Diagnose:** speed, latency under load (bufferbloat), DNS, Wi-Fi band, channel and signal
2. **Router panel:** you log in, and Claude reads the current settings and notes the original values
3. **Fix by symptom:** TV energy mode, a dedicated SSID for the TV, channel width, DNS (only if measurably faster), QoS (only with real SQM)
4. **Verify:** before/after table, rollback of anything that didn't help, a list of what changed and how to undo it

### Safety

- You type every password (router login and Wi-Fi). Claude never does.
- Claude asks before every router change and keeps the old values so it can restore them.
- Claude won't touch your main Wi-Fi name or password, factory reset, firmware or ISP/WAN settings unless you explicitly ask.

### Files

| Path | What |
|---|---|
| [`SKILL.md`](SKILL.md) | The skill: workflow and rules Claude follows |
| [`scripts/measure.sh`](scripts/measure.sh) | DNS comparison, ping and speed test (macOS/Linux) |
| [`references/routers/`](references/routers/) | Per-model notes: menu paths and measured results |

Router notes so far: **ZTE H3600P** (Türk Telekom). PRs with other models are welcome. Leave out MAC addresses, network names, IPs and passwords.

---

## Türkçe

Claude'un ev internetini ve Wi-Fi'ını **güvenli şekilde** ayarlamasını sağlayan bir skill. Claude önce ölçüm yapar, modem panelini tarayıcıda açar, her seferinde tek bir değişiklik önerir ve yapmadan önce sorar. Her değişiklikten sonra tekrar ölçer, işe yaramayanı geri alır.

Şu tür istekler için yapıldı:

- "Akıllı TV'min Wi-Fi'ı kopuyor"
- "TV / oyun konsolu için ayrı ağ kur"
- "İnternetimi hızlandır"
- "Modem ayarlarıma bak"

### Nasıl kullanılır

**1. yol: Claude'a linki ver.** Claude Code'da ya da Claude masaüstü uygulamasında, tarayıcı aracı açıkken (Claude in Chrome ya da uygulamanın kendi tarayıcısı) şöyle de:

> https://github.com/huseyinkesmez/home-network-tuning-skill reposunu oku ve SKILL.md'deki adımlarla TV'mi Wi-Fi'a kur.

**2. yol: Skill olarak kur.** Böylece Claude bir dahaki sefere kendiliğinden kullanır:

```bash
git clone https://github.com/huseyinkesmez/home-network-tuning-skill ~/.claude/skills/home-network-tuning
```

### Ne yapar

1. **Teşhis:** Hız, yük altında gecikme (bufferbloat), DNS, Wi-Fi bandı, kanal ve sinyal
2. **Modem paneli:** Sen giriş yaparsın, Claude mevcut ayarları okur ve eski değerleri not eder
3. **Belirtiye göre çözüm:** TV enerji modu, TV için ayrı ağ, kanal genişliği, DNS (sadece ölçümde gerçekten hızlıysa), QoS (sadece gerçek SQM varsa)
4. **Doğrulama:** Önce/sonra tablosu, işe yaramayanların geri alınması, neyin değiştiği ve nasıl geri alınacağının listesi

### Güvenlik

- Bütün şifreleri (modem girişi ve Wi-Fi) sen yazarsın. Claude yazmaz.
- Claude her modem değişikliğinden önce sorar ve eski değerleri saklar, gerekirse geri yükler.
- Sen açıkça istemedikçe ana Wi-Fi ağının adına ve şifresine, fabrika ayarlarına, yazılım güncellemesine ve operatör/WAN ayarlarına dokunmaz.

### Dosyalar

| Yol | İçerik |
|---|---|
| [`SKILL.md`](SKILL.md) | Skill'in kendisi: Claude'un izlediği adımlar ve kurallar |
| [`scripts/measure.sh`](scripts/measure.sh) | DNS karşılaştırması, ping ve hız testi (macOS/Linux) |
| [`references/routers/`](references/routers/) | Modele özel notlar: menü yolları ve ölçüm sonuçları |

Şimdilik router notu olan model: **ZTE H3600P** (Türk Telekom). Başka modeller için PR gönderebilirsin. MAC adresi, ağ adı, IP ve şifre ekleme.

---

License: MIT
