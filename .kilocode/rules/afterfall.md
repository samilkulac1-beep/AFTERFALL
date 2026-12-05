# AFTERFALL — Sabit Proje Kuralları

- Motor: Godot 4.7.2 (Forward+ / 3D). Tüm oyun dosyaları `afterfall_oyun/` klasöründedir.
- Dil: Kullanıcıyla iletişim ve açıklamalar Türkçe olacak. Klasör, dosya, düğüm (node) ve kod içi isimlendirmeler standart GDScript kurallarına uygun İngilizce (`snake_case` / `PascalCase`) olacak.
- Modülerlik: Her özellik ayrı, küçük ve tek sorumluluklu `.gd` dosyasında yazılacak (bir script mümkünse 250 satırı geçmeyecek).
- Kapsam Sınırı: Sadece istenen görevdeki dosyalara dokun; çalışan diğer script ve sahneleri izinsiz değiştirme veya yeniden yazma.
- Plan Önceliği: Yeni bir özelliğe veya büyük değişikliğe geçmeden önce `notlar/plan.md` dosyasını oku ve onay almadan kod yazma.
- Temiz Kod: Godot 4.7.2 uyumlu, tip güvenli (typed GDScript) ve `@export` ile Inspector'dan ayarlanabilir parametreler kullan.