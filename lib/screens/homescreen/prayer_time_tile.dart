import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

Widget buildPrayerTimeWidget(String prayerName, String prayerTime, {DateTime? nextPrayerTime}) {
  // Define the date format
  final DateFormat timeFormat = DateFormat("HH:mm");

  // Parse the prayerTime string to a DateTime object for today
  DateTime currentTime = DateTime.now();
  DateTime prayerDateTime = DateTime(
    currentTime.year,
    currentTime.month,
    currentTime.day,
    timeFormat.parse(prayerTime).hour,
    timeFormat.parse(prayerTime).minute,
  );

  // Determine if the prayer time is the current or next prayer time
  bool isCurrentTime = nextPrayerTime != null && currentTime.isAfter(prayerDateTime) && currentTime.isBefore(nextPrayerTime);
  bool hasPassed = currentTime.isAfter(prayerDateTime);

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 5),
    child: Container(
      width: 80,
      padding: EdgeInsets.all(6),
      decoration: BoxDecoration(
        border: Border.all(
          color: isCurrentTime ? Colors.orangeAccent : (hasPassed ? Colors.black.withOpacity(.2) : Colors.transparent),
        ),
        borderRadius: BorderRadius.circular(10),
        color: isCurrentTime
            ? Colors.greenAccent.withOpacity(.9)
            : (hasPassed ? Colors.green.withOpacity(.3) : Colors.green.withOpacity(.5)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            prayerName,
            style: GoogleFonts.alata(
              fontSize: 18,
              color: isCurrentTime ? Colors.red : (hasPassed ? Colors.grey : Colors.red),
            ),
          ),
          Text(
            prayerTime,
            style: GoogleFonts.alata(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isCurrentTime ? Colors.black : (hasPassed ? Colors.grey : Colors.black),
            ),
          ),
        ],
      ),
    ),
  );
}
