---
name: token-economy
description: Token kullanımını ve gecikmeyi düşük tut. Doğru boyutta model, küçük işte ajan yok, dosyayı parça parça oku, araç şemalarını ve bağlayıcıları ihtiyaca göre yükle, toplu işi konuşmanın dışına al.
---

# Token ekonomisi

(Bu dosya `SKILL.md`'nin Türkçe okunur sürümüdür; yüklemek istersen adını `SKILL.md` yap.)

## Doğru kadar harca
- **Küçük işte ağır model, plan, ajan yok.** Doğrudan yap. Pratikte her alt ajan yaklaşık 100-350 bin token tutuyor ve devir yavaş.
- **Küçük işte süreç becerisi yok.** Beyin fırtınası ve plan becerileri yalnız yeni özellik ve yeni proje işinde.
- **Kuralı değiştirmeden önce ölç.** Model başına adım süresi ve token payına bak. Yavaşlık çoğunlukla devirden ve fazla adımdan gelir, modelden değil.

## İşe uygun ucuz aracı kullan
- **Araştırma ve "X nerede / Y nasıl çalışıyor":** ucuz, salt-okunur iz sürücü (`iz-surucu`, Haiku). Genel amaçlı ajan açma: pahalı ana modeli miras alır.
- **İz sürücü yazamaz.** Ucuz toplu okuma + yazma için `kalfa`'yı Haiku modeliyle çağır.
- **Yalnız şunlarda devret:** bağımsız paralel parçalar (en fazla üç, aynı dosyaya iki yazan yok) ya da ana bağlamı şişirecek işler.

## Az oku
- Büyük dosyayı bütün okuma. Yeri grep ya da dosya aramasıyla bul, sonra offset ve limit ile oku.
- Yaptığın kontrolü tekrarlama. Bir kez aldığın değerleri (pencere kimliği, URL) yeniden çekme.
- Uzun çıktıyı dosyaya yaz, bağlama kısa özet getir.
- Yeniden araştırmadan önce hafızaya ve proje notlarına ("bilinen tuzaklar") bak. Aynı şeyi iki kez araştırdıysan sonucu yaz ki üçüncüsü olmasın.

## İhtiyaca göre yükle
- **Araç şemaları:** yalnız gereken araçları, tam adıyla, tek arama çağrısıyla getir.
- **Bağlayıcı ve MCP sunucuları:** az kullandıklarını kapalı tut. İş dokununca aç, bitince kapat. Tek seferlik iş için yeni sunucu kurma.

## Toplu ve uzun işler
- **Toplu tarayıcı işi:** her öğe için ayrı araç çağrısı yok. Sayfa içinde döngü kur, ilerlemeyi yerel depoda tut, dakikada bir yokla.
- **Uzun iş:** ilk mesajda süre tahminini, yan etkiyi ve hızlandırma yolunu (örneğin paralel yükleyici) söyle. Şikâyetten sonra gelen hızlandırma önerisi geçtir.
- **Kullanıcı geç cevap verirken** beklemek yerine sıradaki adımı hazırla (sıradaki giriş sayfası, sıradaki uygulama akışı).
