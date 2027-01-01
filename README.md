# jiggler

Bilgisayar boştayken fareyi 1 piksel oynatıp geri getiren küçük bir terminal aracı. Linux'ta çalışır.

*A small terminal tool that moves the mouse 1 px and back while the computer is idle. This branch is for Linux.*

Başka sistem / other systems: [macOS](https://github.com/ServerCetin/jiggler/tree/main-mac), [Windows](https://github.com/ServerCetin/jiggler/tree/main-windows)

## Kurulum ve kullanım

```
git clone -b main-linux https://github.com/ServerCetin/jiggler.git
cd jiggler
```

| | Komut |
|---|---|
| Aç | `./jiggler-on` |
| Kapat | `./jiggler-off` |
| Durum | `./jiggler-status` |

Açtıktan sonra terminali kapatabilirsin, çalışmaya devam eder. Bilgisayar yeniden başlayınca kendiliğinden açılmaz.
Her yerden yalnız `jiggler-on` yazarak çalıştırmak için bu klasörü `PATH`'e ekle.

## Notlar

**X11:** `python3`, `libXss` ve `libXtst` yeterli. Debian ve Ubuntu'da: `sudo apt install python3 libxss1 libxtst6`

**Wayland:** Sanal fare için bir kez izin gerekir. İzin yoksa `./jiggler-on` çalıştırman gereken komutları yazar.
GNOME dışındaki masaüstlerinde boşta kalma süresi okunamadığı için fare sen çalışırken de 30 saniyede bir 1 piksel oynar.

## Ayarlar

| Ortam değişkeni | Varsayılan | Anlamı |
|---|---|---|
| `JIGGLER_INTERVAL` | 30 | Kaç saniyede bir kontrol edilsin |
| `JIGGLER_IDLE` | 25 | Kaç saniye boşta kalınca fare oynasın |

Örnek: `JIGGLER_IDLE=60 ./jiggler-on`

## Kaldırma

`jiggler-off` çalıştır, klasörü sil. Kalan tek şey küçük bir durum klasörü: `~/.local/state/jiggler`.
