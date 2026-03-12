import 'dart:async';
import 'dart:convert';

import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;

class AppBootstrapResult {
  final bool ok;
  final String? errorMessage;

  const AppBootstrapResult._(this.ok, this.errorMessage);

  const AppBootstrapResult.ok() : this._(true, null);
  const AppBootstrapResult.fail(String message) : this._(false, message);
}

class AppBootstrap {
  static const String _defaultCityCode = "1425"; // Bakı

  static Future<AppBootstrapResult> initialize() async {
    await GetStorage.init();
    final box = GetStorage();

    // Namaz vaxtları: cityCode varsa onu, yoksa default.
    final cityCode = (box.read("cityCode") ?? _defaultCityCode).toString();

    try {
      await _ensurePrayerTimes(box: box, cityCode: cityCode);
    } catch (e) {
      // İlk açılışda internet yoxdursa və cache boşdursa fail edək.
      if (box.read("time") == null) {
        return AppBootstrapResult.fail("İnternet bağlantısı yoxdur");
      }
    }

    // Digər dataları cache varsa göstər, sonra arxa planda yenilə.
    unawaited(_refreshHomeTexts(box));
    unawaited(_refreshMovzu(box));

    return const AppBootstrapResult.ok();
  }

  static Future<void> _ensurePrayerTimes({
    required GetStorage box,
    required String cityCode,
  }) async {
    final cached = box.read("time");
    final cachedYear = box.read("yearOfUpdate");
    final cachedCityCode = box.read("prayerCityCode");

    final shouldRefresh = cached == null ||
        cachedYear != DateTime.now().year ||
        cachedCityCode?.toString() != cityCode;

    if (!shouldRefresh) return;

    final url = Uri.parse(
      "https://prayertime-9c462f263294.herokuapp.com/api/dates/json/1.0/allDataYearly?indexOfCity=$cityCode",
    );

    final response = await http.get(url).timeout(
      const Duration(seconds: 15),
      onTimeout: () => throw TimeoutException("Namaz vaxtları yüklənərkən vaxt aşımı"),
    );

    if (response.statusCode != 200) {
      throw Exception("HTTP xətası: ${response.statusCode}");
    }

    final jsonData = jsonDecode(utf8.decode(response.bodyBytes));
    final currentTime = jsonData["data"];

    box.write("time", currentTime);
    box.write("yearOfUpdate", DateTime.now().year);
    box.write("prayerCityCode", cityCode);
  }

  static Future<void> _refreshHomeTexts(GetStorage box) async {
    // Cache kontrolü - eğer bugün yüklenmişse tekrar yükleme
    final lastUpdate = box.read("textDataLastUpdate");
    if (lastUpdate != null && lastUpdate == DateTime.now().day) return;

    final url = Uri.parse("https://www.gozelislam.com/");
    final response = await http.get(url).timeout(
      const Duration(seconds: 10),
      onTimeout: () => throw TimeoutException("Mətn məlumatları yüklənərkən vaxt aşımı"),
    );

    if (response.statusCode != 200) return;

    final document = parser.parse(response.body);

    document.getElementsByClassName("top-block2").forEach((element) {
      final hikmetliSoz = element.children[0].children[2].outerHtml;
      box.write("hikmetliSoz", hikmetliSoz);
      box.write("hikmetliSozshare", element.children[0].children[2].text.toString());
    });

    document.getElementsByClassName("col-md-8 col-sm-12 col-xs-12").forEach((element) {
      final bashliq = element.children[1].children[0].children[2].children[0]
          .children[0].children[0].children[0].text
          .toString();
      final metin = element.children[1].children[0].children[5].outerHtml;
      box.write("bashliq", bashliq);
      box.write("metin", metin);
      box.write("metinshare", element.children[1].children[0].children[5].text.toString());
    });

    box.write("textDataLastUpdate", DateTime.now().day);
  }

  static Future<void> _refreshMovzu(GetStorage box) async {
    // Mövzu dialog cache
    final lastUpdate = box.read("movzuDialogLastUpdate");
    if (lastUpdate != null && lastUpdate == DateTime.now().day) return;

    final url = Uri.parse("https://www.gozelislam.com/");
    final response = await http.get(url).timeout(
      const Duration(seconds: 10),
      onTimeout: () => throw TimeoutException("Mövzu məlumatları yüklənərkən vaxt aşımı"),
    );
    if (response.statusCode != 200) return;

    final document = parser.parse(response.body);

    document.getElementsByClassName("costom4").forEach((element) {
      final bashliq2 = element.children[0].children[0].children[0].children[0].children[0]
          .text
          .toString();
      final metin2 = element.children[0].children[0].children[1].outerHtml;

      box.write("_bashliq2", bashliq2);
      box.write("_metin2", metin2);
      box.write("_metin2share", element.children[0].children[0].children[1].text.toString());
      box.write(
        "_link2",
        element.children[0].children[0].children[0].children[0].attributes['href'].toString(),
      );
    });

    box.write("movzuDialogLastUpdate", DateTime.now().day);
  }
}

