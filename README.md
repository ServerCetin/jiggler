# jiggler

Sen bilgisayardan uzaktayken fareyi 1 piksel oynatıp geri getirir. Ekran uyumaz, Slack ve Teams seni "uzakta" göstermez.
Yalnız boşta kaldığında devreye girer, sen çalışırken fareye karışmaz. Terminalden açılır, arka planda çalışır.

*Keeps your computer awake and your session active by nudging the mouse 1 px while you are idle. macOS, Windows, Linux.*

## Kurulum ve kullanım

```
git clone https://github.com/ServerCetin/jiggler.git
cd jiggler
```

| | macOS ve Linux | Windows (PowerShell ya da cmd) |
|---|---|---|
| Aç | `./jiggler-on` | `.\jiggler-on.cmd` |
| Kapat | `./jiggler-off` | `.\jiggler-off.cmd` |
| Durum | `./jiggler-status` | `.\jiggler-status.cmd` |

Açtıktan sonra terminali kapatabilirsin, çalışmaya devam eder. Bilgisayar yeniden başlayınca kendiliğinden açılmaz.
Her yerden yalnız `jiggler-on` yazarak çalıştırmak için bu klasörü `PATH`'e ekle.

## Sisteme göre notlar

**Windows:** Kurulacak bir şey yok, Windows'un kendi PowerShell'ini kullanır. Git yoksa GitHub'da *Code > Download ZIP* ile indirebilirsin.

**macOS:** İlk açılışta derlenir; `swiftc` yoksa önce `xcode-select --install` çalıştır. Farenin oynaması için
*Ayarlar > Gizlilik ve Güvenlik > Erişilebilirlik* altında terminal uygulamana izin ver, sonra terminali kapatıp aç.

**Linux, X11:** `python3`, `libXss` ve `libXtst` yeterli. Debian ve Ubuntu'da: `sudo apt install python3 libxss1 libxtst6`

**Linux, Wayland:** Sanal fare için bir kez izin gerekir. İzin yoksa `./jiggler-on` çalıştırman gereken komutları yazar.
GNOME dışındaki masaüstlerinde boşta kalma süresi okunamadığı için fare sen çalışırken de 30 saniyede bir 1 piksel oynar.

## Ayarlar

| Ortam değişkeni | Varsayılan | Anlamı |
|---|---|---|
| `JIGGLER_INTERVAL` | 30 | Kaç saniyede bir kontrol edilsin |
| `JIGGLER_IDLE` | 25 | Kaç saniye boşta kalınca fare oynasın |

Örnek: `JIGGLER_IDLE=60 ./jiggler-on`, PowerShell'de `$env:JIGGLER_IDLE=60; .\jiggler-on.cmd`

## Kaldırma

`jiggler-off` çalıştır, klasörü sil. Kalan tek şey küçük bir durum klasörü: macOS ve Linux'ta `~/.local/state/jiggler`,
Windows'ta `%LOCALAPPDATA%\jiggler`.
