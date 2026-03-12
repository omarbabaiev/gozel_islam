import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gozel/screens/homescreen/prayer_time_tile.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PrayerTimesList extends StatefulWidget {
  final Map<String, dynamic> base;

  PrayerTimesList(this.base, this.extra);

  final Map<String, dynamic> extra;
  @override
  _PrayerTimesListState createState() => _PrayerTimesListState();
}

class _PrayerTimesListState extends State<PrayerTimesList> {
  final ScrollController _scrollController = ScrollController();
  final DateFormat timeFormat = DateFormat("HH:mm");


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrentTime();
    });
  }

  void _scrollToCurrentTime() {
    DateTime currentTime = DateTime.now();

    List<Map<String, String>> prayerTimes = [
      {"name": "İmsak", "time": widget.base["imsaq"] ?? "00:00"},
      {"name": "Sübh", "time": widget.base["sabah"] ?? "00:00"},
      {"name": "Günəş", "time": widget.base["gunes"] ?? "00:00"},
      {"name": "İşrak", "time": widget.extra["israk"] ?? "00:00"},
      {"name": "Kərahət", "time": widget.extra["kerahat"] ?? "00:00"},
      {"name": "Zöhr", "time": widget.base["gunorta"] ?? "00:00"},
      {"name": "Əsr", "time": widget.base["ikindi"] ?? "00:00"},
      {"name": "Əsr Sani", "time": widget.extra["asri_sani"] ?? "00:00"},
      {"name": "Şam", "time": widget.base["axsam"] ?? "00:00"},
      {"name": "İşa", "time": widget.base["yatsi"] ?? "00:00"},
      {"name": "İşa Sani", "time": widget.extra["isa_sani"] ?? "00:00"},
      {"name": "Gecə", "time": widget.extra["midnight"] ?? "00:00"},
    ];

    int currentIndex = prayerTimes.indexWhere((prayer) {
      DateTime prayerDateTime = DateTime(
        currentTime.year,
        currentTime.month,
        currentTime.day,
        timeFormat.parse(prayer["time"]!).hour,
        timeFormat.parse(prayer["time"]!).minute,
      );
      return currentTime.isBefore(prayerDateTime);
    });

    if (currentIndex == -1) {
      currentIndex = prayerTimes.length - 1; // Eğer mevcut vakitten sonra hiç vakit yoksa son elemanı göster
    }

    double offset = (currentIndex - 1)* 90.0; // Adjust based on the width of each item

    _scrollController.animateTo(
      offset,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    DateTime currentTime = DateTime.now();
    List<Map<String, String>> prayerTimes = [
      {"name": "İmsak", "time": widget.base["imsaq"] ?? "00:00"},
      {"name": "Sübh", "time": widget.base["sabah"] ?? "00:00"},
      {"name": "Günəş", "time": widget.base["gunes"] ?? "00:00"},
      {"name": "İşrak", "time": widget.extra["israk"] ?? "00:00"},
      {"name": "Kərahət", "time": widget.extra["kerahat"] ?? "00:00"},
      {"name": "Zöhr", "time": widget.base["gunorta"] ?? "00:00"},
      {"name": "Əsr", "time": widget.base["ikindi"] ?? "00:00"},
      {"name": "Əsr Sani", "time": widget.extra["asri_sani"] ?? "00:00"},
      {"name": "Şam", "time": widget.base["axsam"] ?? "00:00"},
      {"name": "İşa", "time": widget.base["yatsi"] ?? "00:00"},
      {"name": "İşa Sani", "time": widget.extra["isa_sani"] ?? "00:00"},
      {"name": "Gecə", "time": widget.extra["midnight"] ?? "00:00"},
    ];

    List<Widget> widgets = [];
    for (int i = 0; i < prayerTimes.length; i++) {
      DateTime currentPrayerTime = DateTime(
        currentTime.year,
        currentTime.month,
        currentTime.day,
        timeFormat.parse(prayerTimes[i]["time"]!).hour,
        timeFormat.parse(prayerTimes[i]["time"]!).minute,
      );
      DateTime? nextPrayerTime;
      if (i < prayerTimes.length - 1) {
        nextPrayerTime = DateTime(
          currentTime.year,
          currentTime.month,
          currentTime.day,
          timeFormat.parse(prayerTimes[i + 1]["time"]!).hour,
          timeFormat.parse(prayerTimes[i + 1]["time"]!).minute,
        );
      }

      widgets.add(buildPrayerTimeWidget(prayerTimes[i]["name"]!, prayerTimes[i]["time"]!, nextPrayerTime: nextPrayerTime));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      child: SizedBox(
        height: 60,
        child: ListView(
          scrollDirection: Axis.horizontal,
          controller: _scrollController,
          children: widgets,
        ),
      ),
    );
  }
}



