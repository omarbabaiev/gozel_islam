# Gözəl İslam Tətbiqi – Mətn və Mövzu Axını Analizi (AI Prompt)

Bu sənəd tətbiqdə mətnlərin haradan gəldiyini, necə parse edildiyini və oxu səhifələrində necə göstərildiyini təsvir edir. AI və ya developer üçün kontekst prompt kimi istifadə oluna bilər.

---

## 1. MƏNBƏ: www.gozelislam.com

Bütün mətn və mövzu məlumatları **https://www.gozelislam.com/** saytından HTTP GET ilə alınır. Parse üçün **`package:html/parser.dart`** (parser.parse) istifadə olunur. HTML DOM-dan elementlər **getElementsByClassName** ilə seçilir.

---

## 2. MƏLUMAT NÖVLƏRİ VƏ PARSE QURULUŞU

### 2.1 Ana səhifə mətnləri (hikmət, başlıq, mətin)

**URL:** `https://www.gozelislam.com/`  
**Fayllar:** `homescreen.dart` (getTextData), `app_bootstrap.dart` (_refreshHomeTexts)

| Key (GetStorage) | CSS Class | DOM yolu | Məzmun |
|------------------|-----------|----------|--------|
| hikmetliSoz | top-block2 | element.children[0].children[2].outerHtml | Hikmət kartı HTML |
| hikmetliSozshare | top-block2 | element.children[0].children[2].text | Hikmət (sadə mətn, paylaş üçün) |
| bashliq | col-md-8 col-sm-12 col-xs-12 | element.children[1].children[0].children[2].children[0].children[0].children[0].children[0].text | Başlıq |
| metin | col-md-8 col-sm-12 col-xs-12 | element.children[1].children[0].children[5].outerHtml | Əsas mətin HTML |
| metinshare | col-md-8 col-sm-12 col-xs-12 | element.children[1].children[0].children[5].text | Mətin (sadə mətn, paylaş üçün) |

**Cache:** `textDataLastUpdate` (gün) – hər gün bir dəfə yenilənir.

---

### 2.2 Mövzu dialog (costom4 – ana səhifədəki mövzu bloku)

**URL:** `https://www.gozelislam.com/`  
**Fayllar:** `homescreen.dart` (getMovzuDialog), `app_bootstrap.dart` (_refreshMovzu)

| Key | CSS Class | DOM yolu | Məzmun |
|-----|-----------|----------|--------|
| _bashliq2 | costom4 | element.children[0].children[0].children[0].children[0].children[0].text | Mövzu başlığı |
| _metin2 | costom4 | element.children[0].children[0].children[1].outerHtml | Mövzu mətni HTML |
| _metin2share | costom4 | element.children[0].children[0].children[1].text | Mətin (sadə) |
| _link2 | costom4 | element.children[0].children[0].children[0].children[0].attributes['href'] | Mövzu səhifə linki |

**Cache:** `movzuDialogLastUpdate` (gün)

---

### 2.3 Günün mövzusu

**URL:** `https://www.gozelislam.com/gunun-sohbeti.html`  
**Fayl:** `homescreen.dart` (getGununMovzusu)

| Key | CSS Class | DOM yolu | Məzmun |
|-----|-----------|----------|--------|
| movzuGun | show-more | element.outerHtml | Günün mövzusu HTML |
| bashliqGun | panel-heading | element.children[0].text | Başlıq |

Əlavə olaraq ana səhifə (`/`) yenidən çəkilir və `bashliq`, `metin`, `metinshare` yenilənir.

---

### 2.4 Maraqlı mövzu (ana səhifədəki “Maraqlı mövzular” kartı)

**URL:** `_link2` (costom4-dan alınan link)  
**Fayl:** `homescreen.dart` (getMovzuPage)

| Key | CSS Class | DOM yolu | Məzmun |
|-----|-----------|----------|--------|
| _bashliq3 | blog-info | element.children[0].text | Başlıq |
| _metin3 | blog-info | element.children[2].children[1].outerHtml | Mətin HTML |
| _metin3share | blog-info | element.children[2].children[1].text | Mətin (sadə) |

---

### 2.5 Dini biliklər – mövzu siyahısı

**URL:** `https://www.gozelislam.com`  
**Fayl:** `all_topics.dart` (DiniBilgilerPage)

| Məlumat | CSS Class | DOM yolu |
|---------|-----------|----------|
| Mövzu adları | col-sm-4 | element.children[0].children[i].text (i=0..7) |
| Linklər | col-sm-4 | element.children[0].children[i].children[0].attributes['href'] |

8 mövzu: papka, papka1, … papka7 və link, link1, … link7.

---

### 2.6 Ən son yenilənən mövzular

**URL:** `https://www.gozelislam.com/`  
**Fayl:** `yenilenen_movzular.dart`

| Məlumat | CSS Class | DOM yolu |
|---------|-----------|----------|
| Mövzu adları | blog-sidebar | element.children[0].children[3,5,7,9,11].text |
| Linklər | blog-sidebar | element.children[0].children[3,5,7,9,11].children[0].attributes['href'] |

5 mövzu (indekslər: 3, 5, 7, 9, 11).

---

## 3. OXU SƏHİFƏLƏRİ (Reader)

### 3.1 DiniReader (URL-dən oxu)

**Fayl:** `lib/screens/menu_pages/dini_bilgiler/reader.dart`  
**Giriş:** `DiniReader(url: Uri)` – mövzu URL-i verilir.

**Axın:**
1. `getData(widget.url)` – HTTP GET ilə səhifə yüklənir.
2. `parser.parse(body)` – HTML parse.
3. **tabbable:** `element.children[1].outerHtml` → `metin10`
4. **blog-info:** `element.children[0].text` → `bashliq10`
5. **Göstəriş:** `HtmlWidget(metin10)` (flutter_widget_from_html) – HTML render.
6. Başlıq: `Text(bashliq10)`

**İstifadə yerləri:** DiniBilgiler1Page, DiniBilgiler2Page, YenilenenMovzular, EnSonElave, SearchResultScreen.

---

### 3.2 GununMovzusuReader (cache-dən oxu)

**Fayl:** `lib/screens/menu_pages/dini_bilgiler/gunun_movzusu.dart`  
**Giriş:** URL yoxdur, yalnız GetStorage.

**Axın:**
1. `box.read("bashliqGun")` – başlıq
2. `box.read("movzuGun")` – mətin HTML
3. **Göstəriş:** `HtmlWidget(box.read("movzuGun"))`

**İstifadə yeri:** Ana səhifədə “Ətraflı oxu” (buildMovzu) → `GununMovzusuReader()`.

---

### 3.3 MaraqliMovzuReader (parametr kimi mətin)

**Fayl:** `lib/screens/homescreen/maraqli_movzu_page.dart`  
**Giriş:** `MaraqliMovzuReader(bashliq, metin)` – başlıq və mətin birbaşa verilir.

**Axın:**
1. `widget.bashliq`, `widget.metin` – parametrlərdən gəlir.
2. **Göstəriş:** `HtmlWidget(widget.metin)`

**İstifadə yeri:** `buildMaraqliMovzular` → “Ətraflı oxu” → `MaraqliMovzuReader(bashliq, metin)`.

---

### 3.4 RecentReader (sonra oxunacaqlar)

**Fayl:** `lib/screens/menu_pages/recent_list/recent_reader.dart`  
**Giriş:** `RecentReader(bashliq, metin)` – DiniReader-dan “Sevimlilər”ə əlavə olunan mətnlər.

---

## 4. HTML RENDER

Bütün HTML mətnlər **`package:flutter_widget_from_html/flutter_widget_from_html.dart`** – **`HtmlWidget(htmlString)`** ilə render olunur. Font: `GoogleFonts.arimaMadurai`, ölçü GetStorage-dan `font` key ilə idarə olunur.

---

## 5. CACHE VƏ SAXLAMA

- **GetStorage** (box) – bütün mətnlər burada saxlanılır.
- Cache açarı: `textDataLastUpdate`, `movzuDialogLastUpdate` (gün).
- Oxu parametrləri: `arxaFon` (white, lightBlueAccent, grey, amber), `font` (ölçü).

---

## 6. QISA AXIN XÜLASƏSİ

```
gozelislam.com (HTTP GET)
    → parser.parse(HTML)
    → getElementsByClassName + children indeksləri
    → GetStorage (box.write)
    → Reader səhifələri (HtmlWidget)
```

**Diqqət:** DOM strukturu saytın HTML-inə bağlıdır. Sayt dəyişərsə, children indeksləri (məs. children[5], children[2]) uyğunsuzluğa səbəb ola bilər.
