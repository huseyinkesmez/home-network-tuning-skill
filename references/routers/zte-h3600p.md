# Router notes: ZTE H3600P (Türk Telekom fiber)

> Part of the [home-network-tuning](../../SKILL.md) skill. Menu paths and measured results for this router.

**[English](#english) · [Türkçe](#türkçe)**

What I tried on a ZTE H3600P V9.0 (Türk Telekom firmware) to make a home connection feel faster — including the "popular tips" that made things **worse**. Every change was measured before and after, and the bad ones were rolled back.

> ⚠️ These are results from **one** line in Türkiye. Your line, ISP and devices may behave differently. Measure first, change one thing at a time, and measure again. The script in [`scripts/measure.sh`](../../scripts/measure.sh) helps with that.

---

## English

### TL;DR

| Change | Result | Keep it? |
|---|---|---|
| Switch DNS to Cloudflare / Google | No gain; the router's own DNS cache was fastest, and some runs were much slower | ❌ Rolled back |
| QoS traffic shaping (upload cap) | Lost upload speed, latency under load barely changed | ❌ Rolled back |
| Separate 5 GHz-only network for the TV | TV stops hopping between bands | ✅ Kept |
| Google TV: turn off **Eco** energy mode | Stops Wi-Fi dropping when the TV idles | ✅ Kept |

### 1. Measure before you touch anything

My first speed test showed **40 / 18 Mbps**. A second test, with nobody else at home using the connection, showed **~100 / 28 Mbps** — the real line speed. The first number was low only because other devices were busy.

Lesson: run the test 2–3 times, at a quiet moment, on a device close to the router.

On macOS:

```bash
networkQuality -s
```

`Responsiveness` in that output shows latency **under load** ("bufferbloat"). That is what makes video calls and games stutter while someone else is uploading.

### 2. DNS: switching to public DNS didn't help

The common tip is "set your DNS to `1.1.1.1` or `8.8.8.8`". On this line it brought no gain. Two measurement days, lookup time in ms:

| DNS server | Day 1 | Day 2 (`measure.sh`, warm cache, median) |
|---|---|---|
| Router (`192.168.1.1`, caches + forwards to the ISP) | ~7 | **2** |
| Türk Telekom resolver | **~6** | 6 |
| Cloudflare `1.1.1.1` | ~47 | 7 |
| Google `8.8.8.8` | ~30 | 18 |

Public resolvers ranged from "about the same" to "several times slower" depending on the day. The ISP's resolver never lost. It also tends to point you to CDN servers inside Türkiye (YouTube, Instagram, etc.), which can matter more than a few milliseconds. The router's default setting (its own cache → ISP) was the best overall.

**Do this instead:** run `scripts/measure.sh` on a few different days. Switch only if a public resolver is **consistently** faster than your router.

Where the setting lives on the H3600P: **Local Network (Yerel ağ) → LAN → LAN Group → Default Group → Primary / Secondary DNS**. Default: primary `192.168.1.1`, secondary `0.0.0.0`.

### 3. QoS / traffic shaping: no help on this router

Latency under upload load was over 2 seconds, so I tried an upload cap a little below line speed — normally the textbook fix for bufferbloat.

| | Without cap | With 25 Mbps cap |
|---|---|---|
| Upload | 28 Mbps | 23 Mbps |
| Latency while uploading | 2.1 s | 2.0 s |

The router's shaper has its own deep buffer, so the delay just moves inside the router. A real fix needs **SQM** (fq_codel / CAKE), which this router does not have. Options:

- A separate router with SQM (for example OpenWrt) behind the ISP router
- Schedule big uploads (cloud photo/backup sync) for the night

Where it lives, if you want to test it yourself: **WAN → QoS → Traffic Shaping** (rule on `WAN_ETH`, rate in bps) **and** the **QoS switch** on the "QoS Global Configuration" tab. The rule does nothing while that switch is off.

### 4. Smart TV dropping Wi-Fi

Symptom: a Google TV (Xiaomi TV, in my case) drops Wi-Fi now and then and reconnects.

**Fix 1: energy mode.** On Google TV, **Eco** mode turns Wi-Fi off when the TV idles or goes to standby. Go to **Settings → System → Power & energy → Energy modes** and pick **Optimized** or **Standard**. If there is a "network standby" / "wake on Wi-Fi" option, turn it on.

**Fix 2: give the TV its own 5 GHz network.** By default both bands share one network name, so the TV can hop between 2.4 GHz and 5 GHz and briefly disconnect. The H3600P supports up to 4 extra networks per band, so you can add one **without touching your main network**:

1. **Local Network → WLAN → Wireless Network Settings**
2. Open **SSID6 (5GHz)**, set it to **On**
3. Network name: e.g. `MyHome_TV`. Security: **WPA2-PSK**, encryption **AES**
4. Set a strong password, then click **Apply** *in the SSID6 block* (each block has its own Apply button)
5. On the TV, join the new network and **forget** the old one so it doesn't switch back

Which band? If the TV is in the same room as the router, use **5 GHz**. If it is several walls away, a 2.4 GHz-only network (SSID2) may be more stable, and it is still enough for 4K streaming (~25 Mbps).

If drops continue, try lowering the 5 GHz channel width from 160 MHz to 80 MHz (**WLAN Advanced**). Some TV Wi-Fi chips are unstable at 160 MHz.

### `scripts/measure.sh`

Compares DNS resolvers and runs a speed/latency test, so you can check before and after each change.

```bash
bash scripts/measure.sh 193.192.98.8   # 193.192.98.8 = Türk Telekom resolver
```

DNS checks need `dig` (built into macOS; on Linux it is in `dnsutils` / `bind-utils`). The speed test uses `networkQuality` on macOS 12+. On other systems the script skips it.

---

## Türkçe

### Özet

| Değişiklik | Sonuç | Kalsın mı? |
|---|---|---|
| DNS'i Cloudflare / Google yapmak | Kazanç yok; en hızlısı modemin kendi DNS önbelleği, bazı ölçümlerde çok daha yavaştı | ❌ Geri alındı |
| QoS trafik şekillendirme (yükleme sınırı) | Yükleme hızı düştü, yük altında gecikme neredeyse değişmedi | ❌ Geri alındı |
| TV için sadece 5 GHz'lik ayrı ağ | TV bantlar arasında gidip gelmiyor | ✅ Kaldı |
| Google TV'de **Eco** enerji modunu kapatmak | TV boşta kalınca Wi-Fi kopmuyor | ✅ Kaldı |

### 1. Bir şeye dokunmadan önce ölç

İlk hız testim **40 / 18 Mbps** çıktı. Evde başka kimse interneti kullanmazken yaptığım ikinci test ise **~100 / 28 Mbps** gösterdi, yani hattın gerçek hızı. İlk sonuç sadece başka cihazlar meşgul olduğu için düşüktü.

Ders: Testi sakin bir anda, modeme yakın bir cihazda 2–3 kez yap.

macOS'ta:

```bash
networkQuality -s
```

Çıktıdaki `Responsiveness` satırı **yük altındaki** gecikmeyi (bufferbloat) gösterir. Biri dosya yüklerken görüntülü görüşmenin ve oyunların kasmasının sebebi budur.

### 2. DNS: Genel DNS'e geçmek işe yaramadı

Yaygın tavsiye "DNS'ini `1.1.1.1` ya da `8.8.8.8` yap". Bu hatta hiçbir kazanç sağlamadı. İki farklı gündeki ölçümler (ms):

| DNS sunucusu | 1. gün | 2. gün (`measure.sh`, ısınmış önbellek, medyan) |
|---|---|---|
| Modem (`192.168.1.1`, önbelleğe alır + operatöre yönlendirir) | ~7 | **2** |
| Türk Telekom DNS | **~6** | 6 |
| Cloudflare `1.1.1.1` | ~47 | 7 |
| Google `8.8.8.8` | ~30 | 18 |

Genel DNS sunucuları güne göre "aşağı yukarı aynı" ile "birkaç kat yavaş" arasında değişti. Operatörün DNS'i hiçbir ölçümde geride kalmadı. Ayrıca YouTube, Instagram gibi sitelerin Türkiye'deki sunucularına yönlendirme eğiliminde, bu da birkaç milisaniyeden daha önemli olabilir. Genel olarak en iyisi modemin varsayılan ayarı oldu (kendi önbelleği → operatör).

**Bunun yerine:** `scripts/measure.sh`'yi birkaç farklı gün çalıştır. Ancak bir genel DNS **sürekli** modeminden hızlı çıkıyorsa değiştir.

H3600P'de ayarın yeri: **Yerel ağ → LAN → LAN Grubu → Default Group → Birincil / İkincil DNS**. Varsayılan: birincil `192.168.1.1`, ikincil `0.0.0.0`.

### 3. QoS / trafik şekillendirme: Bu modemde işe yaramadı

Yükleme sırasında gecikme 2 saniyeyi geçiyordu. Bu yüzden yüklemeye hat hızının biraz altında bir sınır koymayı denedim. Bufferbloat için ders kitabındaki çözüm budur.

| | Sınırsız | 25 Mbps sınırla |
|---|---|---|
| Yükleme | 28 Mbps | 23 Mbps |
| Yüklerken gecikme | 2,1 sn | 2,0 sn |

Modemin hız sınırlayıcısının kendi büyük tamponu var, gecikme sadece modemin içine taşınıyor. Gerçek çözüm için **SQM** (fq_codel / CAKE) gerekiyor ve bu modemde yok. Seçenekler:

- Operatör modeminin arkasına SQM destekli ayrı bir router koymak (örneğin OpenWrt)
- Büyük yüklemeleri (bulut fotoğraf/yedek senkronizasyonu) geceye ayarlamak

Kendin denemek istersen ayarın yeri: **WAN → QoS → Trafik Şekillendirme** (`WAN_ETH` için kural, hız bps cinsinden) **ve** "QoS Genel Yapılandırma" sekmesindeki **QoS Anahtarı**. Anahtar kapalıyken kural hiçbir işe yaramaz.

### 4. Akıllı TV'de Wi-Fi kopması

Belirti: Google TV (benimki Xiaomi TV) arada Wi-Fi'dan kopup tekrar bağlanıyor.

**Çözüm 1: Enerji modu.** Google TV'de **Eco** mod, TV boşta kalınca ya da bekleme moduna geçince Wi-Fi'ı kapatıyor. **Ayarlar → Sistem → Güç ve enerji → Enerji modları** yolundan **Optimize** ya da **Standart**'ı seç. "Ağ bekleme" ya da "Wi-Fi ile uyandır" gibi bir seçenek varsa aç.

**Çözüm 2: TV'ye ayrı 5 GHz ağı.** Varsayılan ayarda iki bant aynı ağ adını kullanıyor. Bu yüzden TV 2.4 GHz ile 5 GHz arasında geçiş yapıp kısa süreli kopabiliyor. H3600P her bant için 4 ek ağa kadar destekliyor, yani **ana ağına dokunmadan** yeni bir ağ açabilirsin:

1. **Yerel ağ → WLAN → Kablosuz Ağ Ayarları**
2. **SSID6 (5GHz)**'yı aç ve **Açık** yap
3. Ağ adı: örneğin `Evim_TV`. Kimlik doğrulama: **WPA2-PSK**, şifreleme **AES**
4. Güçlü bir şifre yaz, sonra *SSID6 bloğundaki* **Uygula**'ya bas (her bloğun kendi Uygula butonu var)
5. TV'de yeni ağa bağlan, eski ağı **unut** ki TV geri geçmesin

Hangi bant? TV modemle aynı odadaysa **5 GHz** kullan. Arada birkaç duvar varsa sadece 2.4 GHz'lik bir ağ (SSID2) daha stabil olabilir, 4K izlemeye (~25 Mbps) de yeter.

Kopmalar devam ederse 5 GHz kanal genişliğini 160 MHz'den 80 MHz'e düşürmeyi dene (**WLAN Gelişmiş**). Bazı TV'lerin Wi-Fi çipi 160 MHz'de kararsız çalışıyor.

### `scripts/measure.sh`

DNS sunucularını karşılaştırır ve hız/gecikme testi yapar. Her değişiklikten önce ve sonra kontrol etmek için kullanabilirsin.

```bash
bash scripts/measure.sh 193.192.98.8   # 193.192.98.8 = Türk Telekom resolver
```

DNS testi için `dig` gerekir (macOS'ta hazır gelir, Linux'ta `dnsutils` / `bind-utils` paketinde). Hız testi macOS 12 ve sonrasında `networkQuality` kullanır, diğer sistemlerde atlanır.
