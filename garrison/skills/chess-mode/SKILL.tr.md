---
name: chess-mode
description: Her kod, otomasyon, entegrasyon, yayın ya da veri değişikliği için kontrollü uygulama yöntemi (satranç modu + otokontrol). Konumu oku, üç hamle sonrasını düşün, kök nedeni kanıtla, en küçük yamayı yap, kendini denetle, kademeli yayınla; uçtan uca kanıt yoksa "çalışıyor" deme.
---

# Satranç modu: üç hamle sonrasını düşün, sonra doğrula

(Bu dosya `SKILL.md`'nin Türkçe okunur sürümüdür; yüklemek istersen adını `SKILL.md` yap.)

Amaç en hızlı değişiklik değil, kanıtlayabildiğin değişikliktir.

## Çalışma sırası

1. **Konumu oku.** Hedef, canlı durum, sürüm, ulaşabildiğin kanıtlar, dokunulmayacak alanlar. Geçmiş iddia canlı doğrulama sayılmaz.
2. **Üç hamle sonrasını düşün.** Değişiklikten sonra (a) normal başarı, (b) kesinti ya da yarım kalma, (c) yanlış ya da çift çalışma ne olur?
3. **Kök nedeni kanıtla.** Üret, tekrarla; üretemiyorsan ekran, günlük, kod ve veriden neyin kesin, neyin hipotez olduğunu ayır. Aynı belirti tekrar geliyorsa belirtiyi yamalama: sayıların ve görünürlüğün tek tanımdan türediğini kur, "banner = liste = API" gibi kilit test ekle; test düzeltmeden önce kırmızı olmalı.
4. **En küçük yama.** Yalnız gereken yere dokun; mevcut veri, kuyruk, kimlik bilgisi ve çalışan özellikleri koru. Alakasız iş başlatma.
5. **Otokontrol.** Sözdizimi, birim ve entegrasyon testi, yeni senaryo, eski senaryo (regresyon), kimlik/oturum doğruluğu, veri bütünlüğü, tekrar çalıştırma güvenliği, hata sonrası yeniden deneme, geri dönüş.
6. **Kademeli yayın.** Önce canlı sürümün hangi commit'ten çıktığına bak. Canlı, main'de olmayan bir daldansa main'den yayınlama (o dalın işi düşer): canlı commit + yamanı ayrı worktree'de birleştir. Çalışan servisi körlemesine ezme; dağıtımı ayrı adım olarak doğrula; onay gerektiren otomatik eylemi onaysız çalıştırma.
7. **Canlıda kanıtla.** Uçtan uca denemediysen "çalışıyor" deme; yalnız statik kontrol yapıldıysa söyle. Canlı sistemde her değişikliği (arayüz, sunucu, bot, eklenti ucu) yayından önce test kullanıcısıyla uçtan uca dene; yalnız birim test ya da sözdizimi kontrolü yetmez. Commit/push "bitti" değildir: bitti = canlıda, gerçek rollerle (masaüstü ve telefon genişliği) çalışırken görüldü.
8. **Sonraki hamleyi raporla.** Ne değişti, ne test edildi, neyi hâlâ doğrulayamadın, gereken tek adım, nasıl geri dönülür.

## Yayın kapısı (hepsi tamamsa "bitti" de)

- [ ] Kök neden kanıtlandı
- [ ] Yama minimum kapsamda
- [ ] Sözdizimi kontrolü geçti
- [ ] Başarı, hata, kesinti ve tekrar çalıştırma testleri geçti
- [ ] Kaynaklar ve sürüm numaraları doğrulandı
- [ ] Canlıda uçtan uca denendi (denenmediyse açıkça yazıldı)
- [ ] Geri dönüş yolu belli

## Veri güvenliği

- **Sessiz bayat veri yok.** Tarama ya da eşitleme hata verirse eski sayı güncelmiş gibi gösterilmez; hata kalıcı kaydedilir ve ekranda görünür.
- **Önce eldeki veri.** "Sayılar neden farklı" sorusunda önce sistemin kendi kayıtlarını karşılaştır (tek sorgu); elle taramak en son çaredir.
- **Desenle silme tehlikelidir.** Kısa bir kelime alakasız kayıtları da yakalar. Tam isim kullan, önce arşive taşı (geri dönüşlü), yolu göster, onay al, sonra sil; müşteri, hasta ya da kişisel kayıt içeren klasörleri atla.
- **Süre sözü verme** ("bugün biter") son çalışma zamanını, mesai saatini ve gereken ayar izinlerini doğrulamadan.

## Arayüz değişikliği

Yayından önce 428 px genişlikte gerçek olayla sına: 16 px'ten küçük giriş alanları iOS'ta sayfayı yakınlaştırır; filtre ve seçiciler listeyi gerçekten değiştiriyor mu; yatay taşma var mı. Ekran görüntülerine kendin bak.
