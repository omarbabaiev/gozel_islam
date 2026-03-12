import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../../constants.dart';
import '../homescreen/homescreen.dart';

class CityIntroScreen extends StatefulWidget {
  const CityIntroScreen({super.key});

  @override
  State<CityIntroScreen> createState() => _CityIntroScreenState();
}

class _CityIntroScreenState extends State<CityIntroScreen> {
  final _box = GetStorage();
  final _searchController = TextEditingController();

  bool _loading = false;
  String _query = "";

  String? get _selectedCityName => _box.read("nameOfCity")?.toString();

  List<int> get _popularIndexes {
    const popular = <String>{"Bakı", "Gəncə", "Sumqayıt", "Şəki", "Lənkəran", "Naxçıvan"};
    final out = <int>[];
    for (var i = 0; i < itemsName.length; i++) {
      if (popular.contains(itemsName[i])) out.add(i);
    }
    return out;
  }

  List<int> get _filteredIndexes {
    if (_query.trim().isEmpty) {
      return List<int>.generate(itemsName.length, (i) => i);
    }
    final q = _query.toLowerCase();
    final out = <int>[];
    for (var i = 0; i < itemsName.length; i++) {
      if (itemsName[i].toLowerCase().contains(q)) out.add(i);
    }
    return out;
  }

  Future<void> _selectCity(int index) async {
    final cityName = itemsName[index];
    final cityCode = itemCodes[index].toString();

    setState(() => _loading = true);

    try {
      HapticFeedback.selectionClick();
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

      _box.write("nameOfCity", cityName);
      _box.write("cityCode", cityCode);
      _box.write("prayerCityCode", cityCode);
      _box.write("time", currentTime);
      _box.write("yearOfUpdate", DateTime.now().year);

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => HomeScreen()),
        (_) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text("İnternet bağlantısı yoxdur", style: GoogleFonts.alata()),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedCityName;
    final filtered = _filteredIndexes;

    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 3,
        centerTitle: true,
        backgroundColor: appBarColor,
        title: Text(
          "Şəhər seçimi",
          style: GoogleFonts.arimaMadurai(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Namaz vaxtları üçün şəhər seçin",
                          style: GoogleFonts.alata(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Seçdiyiniz şəhər yadda saxlanılacaq və namaz vaxtları həmin şəhərə görə göstəriləcək.",
                          style: GoogleFonts.alata(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: "Axtarış (məs: Bakı, Gəncə...)",
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = "");
                                },
                                icon: const Icon(Icons.close_rounded),
                              ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: appBarColor.withOpacity(.25)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: appBarColor, width: 2),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                ),
                if (_query.trim().isEmpty && _popularIndexes.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Populyar şəhərlər",
                            style: GoogleFonts.alata(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _popularIndexes.map((i) {
                              final isSelected = selected == itemsName[i];
                              return ChoiceChip(
                                label: Text(itemsName[i]),
                                selected: isSelected,
                                onSelected: (_) => _selectCity(i),
                                selectedColor: appBarColor.withOpacity(.15),
                                labelStyle: GoogleFonts.alata(
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? appBarColor : Colors.black87,
                                ),
                                side: BorderSide(color: appBarColor.withOpacity(.25)),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                    child: Text(
                      _query.trim().isEmpty ? "Bütün şəhərlər" : "Nəticələr",
                      style: GoogleFonts.alata(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.search_off_rounded, size: 48, color: Colors.black45),
                            const SizedBox(height: 10),
                            Text(
                              "Nəticə tapılmadı",
                              style: GoogleFonts.alata(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Fərqli bir sözlə axtarın.",
                              style: GoogleFonts.alata(color: Colors.black54),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverList.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final index = filtered[i];
                      final isSelected = selected == itemsName[index];
                      return ListTile(
                        leading: Icon(
                          Icons.location_city,
                          color: isSelected ? appBarColor : Colors.black54,
                        ),
                        title: Text(itemsName[index], style: GoogleFonts.alata(fontSize: 16)),
                        trailing: isSelected
                            ? Icon(Icons.check_circle_rounded, color: appBarColor)
                            : null,
                        onTap: () => _selectCity(index),
                      );
                    },
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ],
            ),
          ),
          if (_loading)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withOpacity(.25),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}

