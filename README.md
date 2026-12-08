# 📡 home-network-tuning

### Your Wi-Fi's personal mechanic — a Claude skill that **measures before it touches anything**

**[English](#english) · [Türkçe](#türkçe)**

---

## English

You know the routine. The internet feels slow, you google "how to speed up wifi", and every site says the same three things: *change your DNS to 1.1.1.1! Turn on QoS! Restart the router!*

Then you try them all and… nothing. Or worse, it gets slower, and you have no idea which change did it.

**This skill does it differently.** Give it to Claude and Claude turns into a careful network tech who:

- 🔬 **measures first:** speed, latency under load, DNS, Wi-Fi band, channel and signal
- 🖥️ **opens your router's panel** in the browser and reads what's actually configured
- ✋ **asks before every single change**, and tells you the old value, the new value and why
- 📊 **measures again** after each change
- ↩️ **rolls back** anything that didn't clearly help. No "trust me, it's better now".

### 🧪 Born from a real session

This skill came out of an actual evening of fixing a home network on a Türk Telekom fiber line. Here's what happened:

| What we thought | What the numbers said |
|---|---|
| "The line is slow, only 40 Mbps!" | Other devices were busy. Tested at a quiet moment, the line gave **~100 / 28 Mbps**. |
| "Cloudflare DNS will make it faster" | No gain. The router's own DNS cache was the fastest (**2 ms**), and on one day Cloudflare was **~8× slower** than the ISP's DNS. Rolled back. |
| "QoS will fix the lag while uploading" | Upload dropped from 28 to 23 Mbps, and the lag barely moved (2.1 s → 2.0 s). This router has no real SQM. Rolled back. |
| "The TV's Wi-Fi is just bad" | The TV's **Eco mode** was turning off Wi-Fi when idle, and the TV kept hopping between bands. Fix: energy mode + **a dedicated 5 GHz network just for the TV**. ✅ |

Two of four "obvious" tips were useless here. Without measuring, we'd never have known. The full write-up is in [`references/routers/zte-h3600p.md`](references/routers/zte-h3600p.md).

### 🚀 Get started in 30 seconds

**Option 1 — just drop the link.** In Claude Code or the Claude desktop app, with a browser tool on (Claude in Chrome or the built-in browser), say:

> Read https://github.com/huseyinkesmez/home-network-tuning-skill and follow its SKILL.md. My TV keeps dropping Wi-Fi.

**Option 2 — install it.** Claude will then reach for it by itself whenever you complain about your internet:

```bash
git clone https://github.com/huseyinkesmez/home-network-tuning-skill ~/.claude/skills/home-network-tuning
```

### 🎬 What a session looks like

```text
You:    My TV drops Wi-Fi every evening. Fix it?
Claude: Measuring first… 96/27 Mbps, signal −37 dBm on 5 GHz, ping steady.
        The line is fine. Opening your router at 192.168.1.1. Please log in.
You:    Logged in.
Claude: Both bands share one name, so the TV can hop between them.
        Proposal: create "Home_TV" on free slot SSID6 (5 GHz), WPA2/AES.
        Your main network stays untouched. OK?
You:    Go.
Claude: Filled in everything except the password. Type it and press
        Apply in the SSID6 block. Then on the TV: switch Eco mode off,
        join Home_TV, and forget the old network.
```

### 🧰 What's in the toolbox

| Problem | What Claude tries |
|---|---|
| 📺 Smart TV / streaming box drops Wi-Fi | TV energy mode → dedicated SSID for the TV → 5 GHz width 160 → 80 MHz |
| 🔀 Device hops between 2.4 and 5 GHz | A single-band network just for that device |
| 🧱 Slow far from the router | Band check (2.4 GHz goes through walls better) → mesh/AP advice |
| 🎮 Calls and games lag while someone uploads | Night-time backups → QoS **only if** the router has real SQM |
| 🐢 Sites slow to start loading | DNS comparison over several runs. It switches only if a resolver is *consistently* faster. |
| 📶 2.4 GHz unstable | Channel 1 / 6 / 11, 20 MHz width |

### 🔒 What Claude will never do with this skill

- ❌ Type your passwords. The router login and Wi-Fi passwords are always yours to type.
- ❌ Change your main Wi-Fi name or password. That would disconnect every device in the house.
- ❌ Factory-reset the router, flash firmware, or touch ISP/WAN/PPPoE settings, unless you explicitly ask.
- ❌ Change two things at once. One change, one measurement, so you always know what did what.

And at the end you get a report: what changed, what was rolled back, and **how to undo each change yourself**.

### ↩️ An undo button for your router

Routers have no Ctrl+Z. This skill adds one.

Before every change, Claude writes it into a **change log** on your computer (`~/home-network-changes.md`): the menu path, the exact old value, the new value, why, and the before/after numbers. Passwords are never written down.

Then, today or three weeks later, in any Claude session:

| You say | Claude does |
|---|---|
| "Undo the last change" | Restores the newest active change |
| "Undo #2" | Restores only that change |
| "Put everything back" | Restores every active change, newest first |

Each rollback works the same way: Claude shows what will be restored, waits for your OK, puts back the **exact old value from the log**, reloads the panel to confirm it stuck, and measures again. Created things (a TV network, a QoS rule) get disabled or deleted. If the router offers a config backup, Claude suggests you download it before the first change, as a last-resort safety net.

The log is plain text, so you can undo everything by hand too, without Claude. See the [template and a real example](references/change-log-template.md).

### 📁 Repo layout

| Path | What's inside |
|---|---|
| [`SKILL.md`](SKILL.md) | The brain: the workflow and the rules Claude follows |
| [`scripts/measure.sh`](scripts/measure.sh) | One command for DNS comparison, ping and a speed test with latency under load (macOS/Linux) |
| [`references/routers/`](references/routers/) | Per-model notes: exact menu paths and what was tested |
| [`references/change-log-template.md`](references/change-log-template.md) | The change log format, with a real example |

Run the measurement script on its own:

```bash
bash scripts/measure.sh                 # router vs. Cloudflare / Google / Quad9
bash scripts/measure.sh 193.192.98.8    # also compare your ISP's resolver
```

### ❓ FAQ

**Does it work with my router?** The workflow is router-agnostic. Claude reads whatever panel you have. Models with notes in `references/routers/` just go faster, because Claude already knows the menu paths.

**Do I need a Mac?** No. `measure.sh` runs on macOS and Linux, and SKILL.md also lists the Windows commands. The speed test is built in only on macOS 12+. Elsewhere Claude uses a web-based bufferbloat test.

**Can it break my internet?** Every change needs your OK, and the old value is logged first, so any change can be undone. The risky stuff (reset, firmware, WAN) is off-limits unless you ask.

### 🤝 Add your router

Got a different model? Run the skill, then open a PR with `references/routers/<model>.md`: menu paths, what helped, what didn't, with numbers. **Leave out** MAC addresses, network names, IPs, device lists and passwords.

---

## Türkçe

Hikâyeyi biliyorsun. İnternet yavaş geliyor, "wifi nasıl hızlandırılır" diye arıyorsun ve her sitede aynı üç tavsiye var: *DNS'ini 1.1.1.1 yap! QoS'u aç! Modemi yeniden başlat!*

Hepsini deniyorsun ve… hiçbir şey değişmiyor. Ya da daha kötüsü, internet yavaşlıyor ve hangi ayarın bozduğunu bilmiyorsun.

**Bu skill farklı çalışıyor.** Claude'a verdiğinde Claude dikkatli bir ağ teknisyenine dönüşüyor:

- 🔬 **Önce ölçer:** Hız, yük altında gecikme, DNS, Wi-Fi bandı, kanal ve sinyal
- 🖥️ **Modem panelini** tarayıcıda açar ve gerçekte neyin ayarlı olduğunu okur
- ✋ **Her değişiklikten önce sorar:** Eski değeri, yeni değeri ve nedenini söyler
- 📊 Her değişiklikten sonra **tekrar ölçer**
- ↩️ İşe yaramayan her şeyi **geri alır.** "Bana güven, artık daha iyi" yok.

### 🧪 Gerçek bir denemeden doğdu

Bu skill, Türk Telekom fiber hattında bir akşam boyunca ev ağını düzeltmeye çalışırken ortaya çıktı. Olanlar şöyle:

| Ne sandık | Ölçümler ne dedi |
|---|---|
| "Hat yavaş, sadece 40 Mbps!" | Başka cihazlar interneti kullanıyordu. Sakin bir anda ölçünce hat **~100 / 28 Mbps** verdi. |
| "Cloudflare DNS hızlandırır" | Kazanç yok. En hızlısı modemin kendi DNS önbelleğiydi (**2 ms**), bir gün Cloudflare operatörün DNS'inden **~8 kat yavaş** çıktı. Geri alındı. |
| "QoS yüklemedeki kasmayı düzeltir" | Yükleme 28'den 23 Mbps'e düştü, kasma neredeyse değişmedi (2,1 sn → 2,0 sn). Bu modemde gerçek SQM yok. Geri alındı. |
| "TV'nin Wi-Fi'ı kötü" | TV'nin **Eco modu** boşta kalınca Wi-Fi'ı kapatıyordu, TV bir de bantlar arasında gidip geliyordu. Çözüm: enerji modu + **TV'ye özel 5 GHz ağı**. ✅ |

Dört "herkesin bildiği" tavsiyeden ikisi bu hatta hiçbir işe yaramadı. Ölçmeseydik asla bilemezdik. Ayrıntılar [`references/routers/zte-h3600p.md`](references/routers/zte-h3600p.md) dosyasında.

### 🚀 30 saniyede başla

**1. yol: Linki at.** Claude Code'da ya da Claude masaüstü uygulamasında, tarayıcı aracı açıkken (Claude in Chrome ya da uygulamanın kendi tarayıcısı) şöyle de:

> https://github.com/huseyinkesmez/home-network-tuning-skill reposunu oku ve SKILL.md'yi uygula. TV'min Wi-Fi'ı kopuyor.

**2. yol: Kur.** Bundan sonra internetinden her şikâyet ettiğinde Claude bu skill'i kendiliğinden kullanır:

```bash
git clone https://github.com/huseyinkesmez/home-network-tuning-skill ~/.claude/skills/home-network-tuning
```

### 🎬 Bir oturum nasıl geçiyor

```text
Sen:    TV'min Wi-Fi'ı her akşam kopuyor. Düzeltir misin?
Claude: Önce ölçüyorum… 96/27 Mbps, 5 GHz'de sinyal −37 dBm, ping sabit.
        Hat sağlam. Modemi 192.168.1.1'de açtım, giriş yapar mısın?
Sen:    Giriş yaptım.
Claude: İki bant aynı adı kullanıyor, TV aralarında gidip gelebilir.
        Öneri: boş SSID6 (5 GHz) slotunda "Ev_TV" ağı, WPA2/AES.
        Ana ağına dokunmuyorum. Onaylıyor musun?
Sen:    Yap.
Claude: Şifre dışında her şeyi doldurdum. Şifreyi yaz ve SSID6
        bloğundaki Uygula'ya bas. Sonra TV'de Eco modu kapat,
        Ev_TV'ye bağlan ve eski ağı unut.
```

### 🧰 Alet çantasında neler var

| Sorun | Claude neyi dener |
|---|---|
| 📺 Akıllı TV / medya kutusu Wi-Fi'dan kopuyor | TV enerji modu → TV'ye özel ağ → 5 GHz genişliğini 160'tan 80 MHz'e düşürmek |
| 🔀 Cihaz 2.4 ile 5 GHz arasında gidip geliyor | O cihaza özel tek bantlı ağ |
| 🧱 Modemden uzakta yavaş | Bant kontrolü (2.4 GHz duvarları daha iyi geçer) → mesh/erişim noktası önerisi |
| 🎮 Biri yükleme yaparken görüşme ve oyun kasıyor | Yedeklemeleri geceye almak → modemde gerçek SQM **varsa** QoS |
| 🐢 Siteler geç açılmaya başlıyor | Birkaç ölçümle DNS karşılaştırması. Sadece bir DNS *sürekli* hızlıysa değiştirir. |
| 📶 2.4 GHz kararsız | Kanal 1 / 6 / 11, 20 MHz genişlik |

### 🔒 Claude bu skill'le asla şunları yapmaz

- ❌ Şifrelerini yazmak. Modem girişini ve Wi-Fi şifrelerini her zaman sen yazarsın.
- ❌ Ana Wi-Fi ağının adını ya da şifresini değiştirmek. Evdeki bütün cihazlar kopar.
- ❌ Sen açıkça istemedikçe fabrika ayarlarına dönmek, yazılım yüklemek ya da operatör/WAN/PPPoE ayarlarına dokunmak.
- ❌ Aynı anda iki şeyi değiştirmek. Bir değişiklik, bir ölçüm. Böylece neyin neye yol açtığını her zaman bilirsin.

Sonunda bir rapor alırsın: neyin değiştiği, neyin geri alındığı ve **her değişikliği kendin nasıl geri alacağın**.

### ↩️ Modemine bir "geri al" tuşu

Modemlerde Ctrl+Z yok. Bu skill bir tane ekliyor.

Claude her değişiklikten önce onu bilgisayarındaki bir **değişiklik kaydına** yazıyor (`~/home-network-changes.md`): menü yolu, tam olarak eski değer, yeni değer, neden yapıldığı ve önce/sonra ölçümleri. Şifreler asla yazılmıyor.

Sonra ister bugün ister üç hafta sonra, herhangi bir Claude oturumunda:

| Sen dersin ki | Claude ne yapar |
|---|---|
| "Son değişikliği geri al" | Aktif olan en son değişikliği geri yükler |
| "2 numarayı geri al" | Sadece o değişikliği geri yükler |
| "Her şeyi eski haline getir" | Aktif olan bütün değişiklikleri en yeniden başlayarak geri yükler |

Her geri alma aynı şekilde işliyor: Claude neyi geri yükleyeceğini gösteriyor, onayını bekliyor, **kayıttaki eski değeri birebir** geri yazıyor, paneli yenileyip değerin gerçekten geri geldiğini kontrol ediyor ve tekrar ölçüyor. Sonradan oluşturulan şeyler (TV ağı, QoS kuralı) kapatılıyor ya da siliniyor. Modemde ayar yedeği alma seçeneği varsa Claude ilk değişiklikten önce yedeği indirmeni öneriyor, en son çare olarak.

Kayıt düz bir metin dosyası, yani istersen her şeyi Claude olmadan elle de geri alabilirsin. [Şablon ve gerçek bir örnek](references/change-log-template.md) burada.

### 📁 Repo yapısı

| Yol | İçinde ne var |
|---|---|
| [`SKILL.md`](SKILL.md) | Beyin: Claude'un izlediği adımlar ve kurallar |
| [`scripts/measure.sh`](scripts/measure.sh) | Tek komutla DNS karşılaştırması, ping ve yük altında gecikmeli hız testi (macOS/Linux) |
| [`references/routers/`](references/routers/) | Modele özel notlar: menü yolları ve test sonuçları |
| [`references/change-log-template.md`](references/change-log-template.md) | Değişiklik kaydının formatı ve gerçek bir örnek |

Ölçüm scriptini tek başına da çalıştırabilirsin:

```bash
bash scripts/measure.sh                 # modem vs. Cloudflare / Google / Quad9
bash scripts/measure.sh 193.192.98.8    # operatörün DNS'ini de karşılaştır
```

### ❓ Sık sorulanlar

**Benim modemimle çalışır mı?** Adımlar modemden bağımsız, Claude hangi panel varsa onu okuyor. `references/routers/` altında notu olan modellerde sadece daha hızlı ilerliyor, çünkü Claude menü yollarını zaten biliyor.

**Mac gerekli mi?** Hayır. `measure.sh` macOS ve Linux'ta çalışıyor, SKILL.md'de Windows komutları da var. Hız testi sadece macOS 12 ve sonrasında yerleşik. Diğer sistemlerde Claude web tabanlı bir bufferbloat testi kullanıyor.

**İnternetimi bozabilir mi?** Her değişiklik senin onayını istiyor ve eski değer önceden kayda geçiyor, yani her değişiklik geri alınabilir. Riskli işler (fabrika ayarı, yazılım, WAN) sen istemedikçe yasak.

### 🤝 Kendi modemini ekle

Farklı bir modelin mi var? Skill'i çalıştır, sonra `references/routers/<model>.md` dosyasıyla bir PR aç: menü yolları, neyin işe yarayıp neyin yaramadığı, rakamlarla birlikte. MAC adresi, ağ adı, IP, cihaz listesi ve şifre **ekleme**.

---

License: MIT
