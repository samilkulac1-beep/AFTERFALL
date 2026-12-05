# AFTERFALL — Proje ve Ajan Kuralları

- Motor: Godot 4.7.2 (Forward+ / 3D)
- Çalışma Şekli: Her gün sırayla tek kişi çalışır.
- Kodlama: Tüm kod ve betik düzenlemeleri VS Code içindeki ajanlarla yapılır.
- Modülerlik: Her özellik ayrı ve küçük betik dosyasında tutulur.
- Mevcut Hedef: İlk test sahnesini kurmak ve temel oyuncu hareketi + etkileşim altyapısını başlatmak.

# AFTERFALL — Faz 1 Teknik Uygulama Planı

> Durum: **ONAYLANDI — 2026-12-05.** Onayla birlikte 3 ek detay işlendi: interactor grubu ile sinyal bağlama, `InteractionRay`'e Player exception'ı, HUD'a nişangah noktası.
> Uygulama iki alt fazda: **Faz 1A** (plan güncellemesi + `project.godot` + oyuncu scriptleri + `player.tscn` + `test_room.tscn` jeometrisi), **Faz 1B** (etkileşim scriptleri, test küpleri, HUD).

## Kapsam

- 3D test odası (`test_room.tscn`), birinci şahıs oyuncu kontrolü, temel "her şeyle etkileşim" altyapısı.
- Bu fazda **yok**: envanter, kapı/çekmece/eşya toplama mekanikleri, ses, animasyon, kaydetme, menüler.

## Genel Kararlar

- Tanımlayıcılar İngilizce (Godot geleneği), dosya içi yorumlar Türkçe.
- Fizik: Jolt Physics, renderer: Forward+ / D3D12 — aynen korunur.
- Oyuncu `CharacterBody3D` (`move_and_slide`, Jolt uyumlu).
- Test odası geometrisi CSG kutuları ile (`use_collision` açık) — hızlı prototip.
- Ana sahne: `scenes/test_room.tscn` (`project.godot` → `run/main_scene`).
- Her script tek sorumluluklu, tek dosya; scriptler `scripts/` altında tiplerine göre klasörlenir.

## 1) Klasör ve Dosya Yapısı

```
afterfall_oyun/
├── project.godot                  # [input] ve main_scene güncellenecek
├── scenes/
│   ├── player/
│   │   └── player.tscn            # birinci şahıs oyuncu
│   └── test_room.tscn             # Faz 1 ana test sahnesi
└── scripts/
    ├── player/
    │   ├── player_controller.gd   # yürüme, koşma, zıplama, yerçekimi
    │   ├── player_look.gd         # fare bakışı (yaw/pitch) + fare kilidi yönetimi
    │   └── player_interactor.gd   # RayCast ile hedef bulma + interact tetikleme
    ├── interaction/
    │   ├── interactable.gd        # soyut temel sınıf (class_name Interactable)
    │   └── interactable_debug.gd  # test küpü: renk değiştirir, konsola yazar
    └── ui/
        └── interaction_prompt.gd  # HUD ipucu etiketi (etkileşim metni)
```

| Dosya | Bağlı olduğu düğüm | Sorumluluk |
|---|---|---|
| `player_controller.gd` | `Player` (CharacterBody3D) | Girdi okuma, hız hesabı, yerçekimi, `move_and_slide` |
| `player_look.gd` | `Head` (Node3D) | Fare girişi → yaw (gövde) + pitch (kafa), fare kilidi (ESC/tık) |
| `player_interactor.gd` | `Camera3D` | Her fizik karesinde hedef tespiti, `target_changed` sinyali, `interact` girişini hedefe iletir; `_ready()`'de düğümü `"player_interactor"` grubuna ekler |
| `interactable.gd` | (sadece script, sahne yok) | Sözleşme: `prompt`, `can_interact()`, `interact()` |
| `interactable_debug.gd` | `DebugCube_*` (Area3D) | Sözleşmenin test uygulaması |
| `interaction_prompt.gd` | `HUD/PromptLabel` | İpucu etiketini göster/gizle; `"player_interactor"` grubundan bulduğu interactora bağlanır (node path yok) |

## 2) Interactable Sistemi Mimarisi

### Temel sözleşme (`interactable.gd`)

```gdscript
class_name Interactable
extends Area3D

signal hovered
signal unhovered

@export var prompt: String = "Etkileş"   # HUD'da gösterilecek metin

func can_interact(_actor: Node3D) -> bool:
    return true                           # alt sınıf override eder

func interact(_actor: Node3D) -> void:
    pass                                  # alt sınıf override eder
```

- **Neden Area3D:** Her prop kendi `Area3D`'sini taşır; `RayCast3D.collide_with_areas = true` ile tespit edilir. Fizik gövdeleriyle (duvar, mobilya collision'ı) karışmaz.
- **Neden `class_name`:** Interactor `if collider is Interactable` ile tip kontrolü yapar; yeni mekanikler türetmeden otomatik devreye girer.

### Akış

1. `player_interactor.gd` her `_physics_process` karesinde `InteractionRay` (RayCast3D, uzunluk ~2.5 m, `collide_with_areas = true`) sonucunu kontrol eder. Ray, `_ready()`'de `add_exception()` ile `Player` (CharacterBody3D) gövdesini hariç tutar — oyuncunun kendi kapsülüne takılmaz.
2. Çarpan nesne `Interactable` ise ve `can_interact(player)` true ise hedef olur; hedef değişince `target_changed(prompt)` sinyali çıkar (hedef yoksa `target_cleared`).
3. `interact` girişi basılınca mevcut hedefin `interact(player)` metodu çağrılır.
4. `interaction_prompt.gd` bu sinyallere bağlanıp etiketi günceller — bağlantı `"player_interactor"` grubu üzerinden kurulur (`get_tree().get_nodes_in_group("player_interactor")`), kırılgan node path kullanılmaz. Interactor HUD'ı tanımaz, HUD interactorun mantığını tanımaz.

### Gelecek genişleme (bu fazda yalnızca mimari izin verir, kod yazılmaz)

| Mekanik | Nasıl eklenir |
|---|---|
| Kapı | `door_interactable.gd` (Interactable alt sınıfı) + pivot düğümlü sahne; `interact()` pivotu döndürür |
| Çekmece | `drawer_interactable.gd`; `interact()` eksen boyunca kaydırır |
| Eşya toplama | `pickup_interactable.gd`; `interact()` sinyal yayar + `queue_free()`; envanter autoload'u dinler |
| Basılı tutma (hold) | Taban sınıfa `hold_duration` alanı eklenir; interactor süreyi ölçer |

**Genişleme kuralı:** yeni mekanik = yeni bir `Interactable` alt sınıfı + kendi sahnesi. `player_interactor.gd`, `interaction_prompt.gd` ve oyuncu scriptleri **hiç değişmez**.

## 3) Sahne Hiyerarşileri

### `player.tscn`

```
Player (CharacterBody3D)              [player_controller.gd]
├── CollisionShape3D                  # CapsuleShape3D (h ≈ 1.8 m)
    └── Head (Node3D, y ≈ 1.6)            [player_look.gd]
        └── Camera3D                      [player_interactor.gd; "player_interactor" grubuna eklenir]
            └── InteractionRay (RayCast3D) # -Z yönünde, ~2.5 m, collide_with_areas=true
                                         # _ready()'de Player add_exception() ile hariç tutulur
```

### `test_room.tscn` (ana sahne)

```
TestRoom (Node3D)
├── WorldEnvironment                  # orta aydınlık ortam
├── DirectionalLight3D                # gölgeler açık
├── Level (Node3D)
│   ├── Floor (CSGBox3D, use_collision)      # ~12×12 m zemin
│   ├── Wall_N / Wall_S / Wall_E / Wall_W     # CSGBox3D, use_collision
│   └── Obstacles (2-3 adet CSG kutusu)       # zıplama/çarpma testi
├── Player (player.tscn instance)
├── Props (Node3D)
│   ├── DebugCube_A (Area3D)          [interactable_debug.gd]  # prompt: "Test et"
│   ├── DebugCube_B (Area3D)          [interactable_debug.gd]  # prompt: "Renk değiştir"
│   └── DebugCube_C (Area3D)          [interactable_debug.gd]  # prompt: "Selamla"
└── HUD (CanvasLayer)
    ├── Crosshair (ColorRect)         # ekran tam ortasında 4×4 px nişangah noktası
    └── PromptLabel (Label)           [interaction_prompt.gd]  # ekran altı-orta
```

### Etkileşimli prop kalıbı (her `DebugCube_*` için)

```
DebugCube_A (Area3D, monitoring)
├── CollisionShape3D                  # BoxShape3D
└── MeshInstance3D                    # BoxMesh (material_override ile renk değişimi)
```

## 4) Input Map (project.godot → `[input]`)

Tüm eylemler editörün Input Map sekmesinden eklenir, **physical keycode** ile (klavye düzeninden bağımsız).

| Aksiyon | Tuş | Amacı |
|---|---|---|
| `move_forward` | W | İleri |
| `move_back` | S | Geri |
| `move_left` | A | Sola strafe |
| `move_right` | D | Sağa strafe |
| `jump` | Space | Zıplama |
| `sprint` | Left Shift | Koşma (hız çarpanı, `@export`) |
| `interact` | E | Etkileşim |
| `release_mouse` | Escape | Fare kilidini aç |

Not: `ui_cancel` yerine özel `release_mouse` aksiyonu kullanılır (niyet açık olsun). Fare tekrar kilitlenmesi: `player_look.gd` pencereye tıklanınca `Input.MOUSE_MODE_CAPTURED` yapar.

## 5) `project.godot` değişiklikleri (yalnızca bunlar)

- `[application] run/main_scene = "res://scenes/test_room.tscn"`
- `[input]` bölümüne yukarıdaki 8 aksiyon eklenecek.
- Mevcut `display`, `physics`, `rendering` ayarlarına dokunulmaz.

## 6) Kabul Kriterleri (Faz 1 doğrulama listesi)

- [ ] F5 → `test_room.tscn` açılır, fare otomatik kilitlenir.
- [ ] WASD ile düz hareket, duvarlarda takılma yok; Space ile zıplama; Shift ile koşma.
- [ ] Fare ile yaw + pitch akıcı; gövde yatayda döner, kafa dikeyde (±90° sınırı).
- [ ] Bir küpe bakınca ekranın altında ipucu metni çıkar, bakış uzaklaşınca kaybolur.
- [ ] E ile küp tepki verir (renk değişimi + konsol çıktısı); her küp kendi `interact()` davranışını gösterir.
- [ ] ESC fareyi serbest bırakır; pencereye tıklayınca tekrar kilitlenir.
- [ ] Duvarın arkasındaki küp algılanmaz (ray duvarda durur).
- [ ] Kod incelemesi: hiçbir script 100 satırı aşmıyor; her script tek sorumlulukta.

## 7) Riskler ve Notlar

- `RayCast3D.collide_with_areas` unutulursa hiçbir Interactable algılanmaz — interactor kurulurken ilk ayar.
- `InteractionRay` `_ready()`'de `Player`'ı `add_exception()` ile hariç tutmazsa ray oyuncunun kendi kapsülünde durur — ilk kurulum adımı.
- `interaction_prompt.gd` interactora yalnızca `"player_interactor"` grubu üzerinden bağlanır; node path sahne taşınırken kırılır, grup kırılmaz.
- CSG kutuları `use_collision` ile StaticBody gibi davranır; ray gövdelerde doğal olarak durur (istenen davranış).
- Jolt + CharacterBody3D kombinasyonu 4.7.2'de standart ve desteklenir.
- Faz 1 sonrası ilk genişleme adayı: `DoorInteractable` (mimarinin sınanması için).

## Uygulama Adımları (onay sonrası)

> **Faz 1A:** adım 1–2 + `player_controller.gd`, `player_look.gd`, `player.tscn`, `test_room.tscn` (jeometri, ışık, WorldEnvironment, Player instance).
> **Faz 1B:** etkileşim scriptleri (`interactable.gd`, `interactable_debug.gd`, `player_interactor.gd`, `interaction_prompt.gd`), `DebugCube_*` prop'ları ve HUD (Crosshair + PromptLabel).
> Her dosya/dosya grubu sonrasında kullanıcı onayı beklenir.

1. `notlar/plan.md` dosyasına bu planı ekle (mevcut kurallar bölümü korunur).
2. `project.godot` → Input Map aksiyonlarını ve `run/main_scene` değerini ekle.
3. `scripts/interaction/interactable.gd` ve `interactable_debug.gd` dosyalarını oluştur.
4. `scripts/player/` altındaki üç scripti oluştur.
5. `scripts/ui/interaction_prompt.gd` dosyasını oluştur.
6. `scenes/player/player.tscn` sahnesini kur (hiyerarşi bölüm 3'te).
7. `scenes/test_room.tscn` sahnesini kur; `DebugCube_*` prop'larını yerleştir.
8. Kabul kriterlerini (bölüm 6) uygula ve işaretle.
