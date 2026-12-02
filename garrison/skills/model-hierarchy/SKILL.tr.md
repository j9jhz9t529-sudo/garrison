---
name: model-hierarchy
description: Garrison'ın modeller ve ajanlar arasındaki iş bölümü. Varsayılan ana oturum işi kendisi yapar; planlayıcı model yalnız büyük işte plan yazar; en güçlü model kurtarır; en ucuz model tarar. Yönlendirme tablosu ve ajan brifi şablonu içerir.
---

# Model iş bölümü

(Bu dosya `SKILL.md`'nin Türkçe okunur sürümüdür; yüklemek istersen adını `SKILL.md` yap.)

| Rol | Model | İşi |
|---|---|---|
| Ana oturum (varsayılan) | Sonnet | Ana yazılımcı ve uygulayıcı. Günlük işin neredeyse tamamını kendisi yapar: kod, belge, test, yayın, tarayıcı. |
| Planlayıcı | Fable | Yalnız büyük işte: planı dosyaya yazar, Sonnet oturumuna devreder, durur. Kod yazmaz. |
| `usta` | Opus | Kurtarıcı: acil arıza, ana oturumun iki denemede çözemediği sorun, veri/kimlik/ödeme/güvenlik riski. |
| `kalfa` | Sonnet (toplu mekanik işte Haiku) | Bağımsız paralel parçalar ve ana bağlamı şişirecek toplu işler. |
| `iz-surucu` | Haiku | Salt-okunur iz sürücü: "X nerede / Y nasıl çalışıyor". |

Hedef iş payı: planlayıcı %5, kurtarıcı %15, ana oturum %70, iz sürücü %10. Ana oturum kullanıcıdan çok düzeltme alıyorsa pay kayıyordur; kuralı değiştirmeden önce ölç.

## Yönlendirme (kararı ana oturum verir; kullanıcı model adı söylemez)

| İş | Kim |
|---|---|
| Soru, düzeltme, kod, belge, test, yayın, tarayıcı | ana oturumun kendisi |
| 5'ten fazla dosya taraması, "nerede / nasıl çalışıyor" | `iz-surucu` |
| Toplu mekanik iş (yeniden adlandırma, biçim dönüştürme, toplu okuma-yazma) | `kalfa`, Haiku modeliyle |
| Bağımsız paralel parça | `kalfa`, en fazla üç, aynı dosyaya iki yazan yok |
| Bir sorunda iki başarısız deneme; canlı arıza; veri/kimlik/ödeme riski | `usta`, dar brifle |
| Kullanıcı canlı bekliyor ve acil | oturumu güçlü modele hızlı modda al, sonra geri dön |
| Büyük iş: yeni ürün, mimari değişiklik, 3+ proje, çok günlük iş ya da kullanıcı "plan" der | planlama oturumu |

## Ajan brifi

**Hedef · Dosyalar · Dokunulmayacaklar · Bitti ölçütü (hangi test ya da ekran) · Proje tuzakları (notlardan) · Daha iyi yol** ("istenen yoldan belirgin iyisini görürsen uygulamadan önce raporla").

Sonucu kendin denetle. Eksikse aynı ajana mesaj at; yeni ajan açma. Ajanın raporunu kullanıcıya kopyalama, kısa sonucu ver.

## Korkuluklar

- Herkese açık içeriği değiştiren tarayıcı işini (sosyal medya gönderisi, ayar, arşiv) alt ajan yapmaz; ana oturum yapar.
- Canlıya alacak işte önce yerelde hazırla ve test et, sonra bir kez "Canlıya alayım mı?" diye sor. Alt ajan yayınlayacaksa kullanıcının onay sözünü brife alıntıla.
- "X olunca Y yap" türü zamanlanmış görev kendini silemez; kurarken bitiş tarihi koy.

## Kendini eğitme

Düzeltme, tuzak, yavaşlık ya da tekrar eden hatadan çıkan her ders aynı oturumda tek satır olarak yazılır: kural dosyasına (genel dersler) ya da proje notlarına (projeye özgü). Kullanıcının düzeltmesini tarihiyle alıntıla. Var olan dersin ikinci satırını açma; var olanı güçlendir.
