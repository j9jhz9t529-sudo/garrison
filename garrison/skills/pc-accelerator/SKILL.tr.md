---
name: pc-accelerator
description: Windows PC işinde ekran görüntüsü almadan çalış. Dosya bulma, masaüstü uygulaması, sayfa okuma/test ve tekrarlanan elle iş için en ucuz ve hızlı aracı, komutlarını ve sınırlarını verir. Kullanıcı PC'yi kullanırken arka planda çalışır (fare, odak, ön plana getirme yok). Ekran görüntüsü almadan ve tarayıcı sekmesi açmadan önce kullan; "çok yavaşsın" şikâyetinde de.
---

# PC kullanımı (Windows hızlandırıcı)

(Bu dosya `SKILL.md`'nin Türkçe okunur sürümüdür; yüklemek istersen adını `SKILL.md` yap. Komutlar ve `uia.ps1` aynı kalır.)

Amaç: aynı işi daha az adım, daha az görsel, daha az bağlamla yapmak.

## Araç sırası (ilk uyan kullanılır)

1. **CLI, API, PowerShell ya da bağlayıcı.** Bağlayıcıda (posta, sürücü, bulut) ya da komut satırında çözülen iş tarayıcıya ve ekrana taşınmaz.
2. **Dosya bulma: `es` (Everything CLI).** Diski `Get-ChildItem -Recurse` ya da geniş Glob ile tarama. Glob/Grep yalnız proje klasöründe.
3. **Tarayıcı:**
   - Oturum gerekmeyen sayfa, kendi sitemiz, test: ayrı profille `playwright-cli`. Sayfa özeti dosyaya yazılır, bağlama yalnız yolu gelir.
   - Kullanıcının oturumu gereken site: tarayıcı eklentisi, tek sekme. Okuma ve tıklama sayfa JavaScript'iyle, adımlar toplu. `navigate` ve sekme bağlamı çağrıları her seferinde ~1.700 karakter döndürür; gereksiz çağırma.
4. **Masaüstü uygulaması: `uia.ps1`** (pakette; Windows'un kendi UI Automation'ı, kurulum yok). Resim yerine metin döner. Tarayıcıları ve terminalleri bilerek reddeder.
5. **Tekrarlanan iş:** aynı elle iş ikinci kez gelirse betik (PowerShell/node) + Görev Zamanlayıcı. Her seferinde yapay zekâyı çağırma.
6. **Son çare: ekran görüntüsü.** Ölçek 0.5, yalnız gereken bölgeyi yakınlaştır, adımları topla, sonda bir kez bak.

## Komutlar

```
# Dosya (Everything; tüm diskler, ~0,1-0,2 sn)
es -n 20 "rapor.docx"
es -n 20 ext:pst
es -n 20 path:projem NOTLAR.md
es -n 20 dm:today ext:pdf

# Masaüstü (uia.ps1; komut adları Türkçe)
powershell -File uia.ps1 pencereler -Ara outlook        # pencere listesi: hwnd | süreç | başlık
powershell -File uia.ps1 oku   -Pencere <hwnd|başlık>   # görünen metin (diyalog durumu, hata yazısı)
powershell -File uia.ps1 liste -Pencere <hwnd> -Tur Button,Edit
powershell -File uia.ps1 tikla -Pencere <hwnd> -Ad 'Hesap ekle'
powershell -File uia.ps1 yaz   -Pencere <hwnd> -Ad 'E-posta' -Metin 'ad@ornek.com'
powershell -File uia.ps1 bekle -Pencere <hwnd> -Ad 'Başarılı' -Sure 30    # sabit bekleme yerine
powershell -File uia.ps1 kapat -Pencere <hwnd>
powershell -File uia.ps1 bosta                                   # kullanıcı kaç sn'dir boşta, ön pencere ne
powershell -File uia.ps1 tikla -Pencere <hwnd> -Ad 'Gönder' -Onde   # fare/odak ancak gerekirse: 5 sn boşta bekler, sonra fare ve pencereyi geri koyar

# Oturumsuz tarayıcı
playwright-cli open https://ornek.com
playwright-cli snapshot
```

Dosya aramayı bir kez kur: `winget install voidtools.Everything voidtools.Everything.Cli`.

## Kurallar

- **Ekran görüntüsü** yalnız UIA, JavaScript ya da metinle okunamayan şey için; her adımdan sonra değil.
- **Bekleme:** sabit uyku yok. `uia ... bekle` ya da sayfada JavaScript ile koşul beklemesi.
- **Dosya okuma:** önce yeri bul (`es`, Grep), sonra offset ve limit ile ilgili kısmı oku.
- **Aynı sorgu iki kez atılmaz.** Pencere kimliği ve OAuth adresi gibi değerleri bir kez al.
- **Güvenlik:** bu araçlar tarayıcıya ve terminale tıklamaz, yazmaz; bu sınır başka araçla dolanılmaz. Şifre yazılmaz. Everything'in HTTP/ETP sunucusu kapalı kalır.

## Arka plan modu (varsayılan): kullanıcının PC kullanımını engelleme

Kullanıcı PC'yi kullanırken iş yapılır. İş onun faresini, klavyesini ve ekranını almaz.

1. **Ekran, odak ve fare gerektirmeyen yolu seç:** CLI, API, PowerShell, bağlayıcı; `playwright-cli` (ayrı profil); `uia` (Invoke, Toggle, Select ve Value eylemleri odaksız ve faresiz çalışır).
2. **Kullanıcı çalışırken yasak:** SendKeys, fareyi oynatma, pencereyi öne getirme, tam ekran görüntüsü, masaüstü kontrolüyle fareyi ele geçirme, kullanıcının panosunu ezme. `uia` varsayılanda bunların hiçbirini yapmaz: adım fare ya da odak gerektiriyorsa YAPMAZ, nedenini söyler (çıkış kodu 9); simge durumundaki pencereyi geri yüklemez (yalnız not düşer).
3. **Tarayıcı:** sekmeyi arka planda aç, öne getirme, tek sekme; kullanıcının açık sekmesine dokunma.
4. **Ön plan gerçekten gerekiyorsa (`-Onde`):** önce `uia bosta`. Betik kullanıcı 5 sn girdi yapmayana kadar bekler (en çok 30 sn; olmazsa vazgeçer, çıkış kodu 10), işten sonra fareyi ve önceki ön pencereyi geri koyar. Kullanıcı aktifse başka işe geç, sonra yeniden dene; zorlama.
5. **Uzun ve ağır iş:** gizli pencere ve düşük öncelik: `Start-Process -WindowStyle Hidden`, süreç önceliği `BelowNormal` (çok ağırsa `Idle`); zamanlanmış işte Görev Zamanlayıcı `-Hidden` ve `-RunOnlyIfIdle`. Pencere açan komutlardan kaçın (`start`, `Invoke-Item`, belgeyi Word'de açıp dönüştürme). `uia.ps1` kendini zaten `BelowNormal` çalıştırır.
6. **Kullanıcıyı beklerken** (giriş, onay) önüne pencere koyma; sıradaki adımı hazırla.
7. **Temizlik:** açtığın pencereleri kapat (`uia ... kapat`), artık pencere bırakma.
8. **Sınır:** simge durumundaki WebView2 penceresi (yeni Outlook) arka planda okunamaz. Posta bağlayıcısı ya da API kullan, ya da kullanıcı boştayken `-Onde`.

## Bilinen tuzaklar

- Simge durumundaki WebView2 penceresi (yeni Outlook) içeriğini vermez. `uia` geri yükler ama öne getirmez.
- Yeni Outlook'u uygulama başlatıcıyla açmak her seferinde yeni pencere açabilir (bir kez 9 birikti). Açık olanı `pencereler -Ara` ile bul, fazlasını `kapat` ile kapat.
- Everything açılışta ~30 sn indeksler. `es` "IPC not found" derse `Everything.exe -startup` çalıştır.

## Windows ve PowerShell tuzakları

- **Kodlama (PowerShell 5.1):** `Get-Content` / `Set-Content -Encoding utf8` UTF-8 dosyayı ANSI okuyup Türkçe karakterleri bozar ve BOM ekler. Metin ve JSON düzenlemesini editör aracı, node ya da `python -I` ile yap.
- **Python ve Windows yolu:** yol metnindeki `\v`, `\t` gibi kaçışlar sessizce bozar. Yolu `/` ya da `chr(92)` ile kur.
- **Uzak betikte Türkçe desen:** İ, Ğ, Ş içeren regex `Invoke-Command -FilePath` ile gönderilince uzakta bozulur, eşleşme 0 döner. Bunlar için `-ScriptBlock` (satır içi), `-FilePath`'i yalnız ASCII betiklerde kullan.
- **PDF okuma:** dosya okuyucu PDF sayfası çizemez. Sayfaları `python -I` + pymupdf ile PNG'ye çevirip bak.
- **Disk boyutu:** Bash `du` sistem diskini eksik görebilir; PowerShell + küçük C# dizin taramasıyla ölç. Disk dolunca önce güvenlik yazılımı günlüklerine, hazırda bekletme dosyasına, temp'te kalan tarayıcı profillerine bak.
- **Denetimli klasör erişimi (fidye koruması):** Belgeler ve Masaüstü'nde betiğin dosya taşımasını/silmesini engeller. Tek yönetici betiğinde uygulamaya geçici izin ver, `finally` içinde kaldır.
- **Ağır disk işi** (yüzlerce GB zip, DISM): düşük öncelikte çalıştır, önce boş disk alanını söyle.
- **Bulut sanal sürücü:** tarayıcı eklentisini ya da otomasyon dosyasını bulut sanal sürücüsünden yükleme; açılışta tarayıcı sürücüden önce açılır, eklenti sessizce yüklenmez. Yerel klasörden yükle.
- **Program kurulumu:** kurmadan önce tek satırla hangi hesapla gireceğini ve neyi eşitlemeye başlayacağını söyle; varsayılan kurulum kullanıcı klasörlerinin tamamını yedeklemeye başlayabilir.
- **Tarayıcılar:** kullanıcının tarayıcısını asla kapatma/yeniden başlatma; tek sekmeyle çalış. Salt-okunur masaüstü aracıyla değil, tıklayabilen araçla (tarayıcı eklentisi) çalış; kullanıcıya tıklama yolu tarif etme. Ortak tarayıcı profilinde bir sitede oturum açık hesabı değiştirmek o sitedeki öbür oturumların işini bozar: önce haber ver, iş bitince eski hesaba dön.

## Bir kez ölçüldü

| İş | Önce | Sonra |
|---|---|---|
| Ada göre dosya bulma | kullanıcı klasöründe `Get-ChildItem -Recurse`: 102 sn | `es`, tüm diskler: 0,2 sn |
| Diyalog durumunu okuma | ekran görüntüsü, ~400-1.600 görsel token | `uia oku`: 0,9 sn, ~15 satır metin |
| Sayfa açıp okuma | tarayıcı eklentisi `navigate`: çağrı başına ~1.700 karakter | `playwright-cli`: 3,2 sn, bağlamda 401 karakter |
