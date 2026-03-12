import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:gozel/Constants.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:get_storage/get_storage.dart';
import '../share_hikmet_card/image_model.dart';
import 'package:jiffy/jiffy.dart';

class EditTimeImage extends StatefulWidget {
  final int index;
  final String text;
  final String link;
  final String hero;
  final double height;
  final int size;
  final ImageModel data;

  const EditTimeImage(
    this.link,
    this.text,
    this.hero,
    this.height,
    this.data,
    this.size,
    this.index, {
    super.key,
  });

  @override
  State<EditTimeImage> createState() => _EditTimeImageState();
}

class _EditTimeImageState extends State<EditTimeImage> {
  final GlobalKey previewContainer = GlobalKey();
  Color pickerColor = Color(0xffffffff);
  Color pickerColorFilter = Color(0xffffffff);
  GetStorage box = GetStorage();

  var zor;
  List months = [
    'Yanvar',
    'Fevral',
    'Mart',
    'Aprel',
    'May',
    'İyun',
    'İyul',
    'Avqust',
    'Sentyabr',
    'Oktyabr',
    'Noyabr',
    'Dekabr'
  ];

  List weekday = [
    "Bzr. ertəsi",
    "Çər. axşamı",
    "Çərşənbə",
    "Cümə axşamı",
    "Cümə",
    "Şənbə",
    "Bazar"
  ];

// ValueChanged<Color> callback
  void changeColor(Color color) {
    setState(() => pickerColor = color);
  }
  void changeColorFilter(Color color) {
    setState(() => pickerColorFilter = color);
  }
  double _blur = 0;
  double _shadow = 0.5;
  Offset offset = Offset.zero;
  var _initStyle = GoogleFonts.kanit();
  var sayi = Jiffy.now().dayOfYear;
  late int _currentIndex;
  Size? _posterLogicalSize;

  @override
  void initState() {
    zor = box.read("time");
    offset = Offset(0, 170);
    _currentIndex = widget.index;
    // TODO: implement initState
    super.initState();
  }

  void _resetStyles() {
    setState(() {
      pickerColor = const Color(0xffffffff);
      pickerColorFilter = const Color(0xffffffff);
      _blur = 0;
      _shadow = 0.5;
    });
  }

  Future<void> _shareCalendarImage() async {
    try {
      setState(() => _isLoading = true);

      await Future<void>.delayed(const Duration(milliseconds: 16));

      final renderObject = previewContainer.currentContext?.findRenderObject();
      final boundary = renderObject is RenderRepaintBoundary ? renderObject : null;
      if (boundary == null) {
        throw StateError("Təqvim posteri hazır deyil.");
      }

      final logical = _posterLogicalSize;
      final maxSide = logical == null
          ? null
          : math.max(logical.width, logical.height).clamp(1, double.infinity);

      // 1080 hedef: çoğu durumda yeterli ve hızlı.
      final pixelRatio = maxSide == null ? 3.0 : (1080 / maxSide).clamp(1.0, 6.0);

      final uiImage = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await uiImage.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw StateError("Şəkil export alınmadı.");

      final Uint8List bytes = byteData.buffer.asUint8List();
      final now = DateTime.now().millisecondsSinceEpoch;

      await Share.shareXFiles(
        [
          XFile.fromData(
            bytes,
            mimeType: "image/png",
            name: "teqvim_$now.png",
          ),
        ],
        text: "Dini Mövzular, Söhbətlər və Sual-Cavab www.gozelislam.com\n$textShareText",
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Paylaşım alınmadı: $e"),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openControlsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Theme.of(sheetContext)
                            .colorScheme
                            .onSurface
                            .withOpacity(.2),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.tune_rounded, color: appBarColor),
                        const SizedBox(width: 8),
                        Text(
                          "Düzəliş",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: Theme.of(sheetContext).colorScheme.onSurface,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: "Sıfırla",
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _resetStyles();
                          },
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.filter_frames_outlined, color: Colors.red),
                      title: Text("Arxa fon parlaqlığı", style: GoogleFonts.alatsi()),
                      trailing: SizedBox(
                        width: 160,
                        child: Slider(
                          value: _shadow,
                          min: 0.2,
                          max: 0.95,
                          onChanged: (v) {
                            setState(() => _shadow = v);
                            setSheetState(() {});
                          },
                        ),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.blur_circular, color: Colors.red),
                      title: Text("Blur", style: GoogleFonts.alatsi()),
                      trailing: SizedBox(
                        width: 160,
                        child: Slider(
                          value: _blur,
                          min: 0,
                          max: 12,
                          onChanged: (v) {
                            setState(() => _blur = v);
                            setSheetState(() {});
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _showModalSheetFilter();
                            },
                            icon: const Icon(Icons.filter_alt_rounded),
                            label: const Text("Filtr"),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _showModalSheet();
                            },
                            icon: const Icon(Icons.format_color_text_rounded),
                            label: const Text("Mətn rəngi"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      appBar:   AppBar(
    actions: [
    TextButton.icon(
      icon: Icon(Icons.share, color: Colors.white70,),
        onPressed: () async{
      await _shareCalendarImage();
    },
        label: Text("Paylaş", style: GoogleFonts.poppins(fontSize: 20 , fontWeight: FontWeight.bold, color: Colors.white )))
    ],
    
    scrolledUnderElevation: 3,
    centerTitle: true,
    backgroundColor: appBarColor,
    title: Text("Düzəliş et", style: GoogleFonts.arimaMadurai(color: Colors.white, fontWeight: FontWeight.bold, ),),

    ),


    body: Stack(
      children: [
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
            RepaintBoundary(
              key: previewContainer,
              child: SizedBox(
                height: (size.height * 0.42).clamp(320, 520).toDouble(),
                child: Hero(
                  tag: widget.hero,
                  child: ClipRect(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        _posterLogicalSize = Size(
                          constraints.maxWidth,
                          constraints.maxHeight,
                        );

                        return Stack(
                          children: [
                            Swiper(
                              onIndexChanged: (value){
                                setState(() {
                                  _currentIndex = value;
                                });
                              },
                              index: _currentIndex,
                              itemCount: widget.data.hits.length,
                              itemBuilder:(context, index){
                                final filter = pickerColorFilter.value == 0xffffffff
                                    ? null
                                    : ColorFilter.mode(pickerColorFilter, BlendMode.color);

                                return
                                  Container(
                                    height: 350,
                                    decoration: BoxDecoration(
                                        color: Colors.black,
                                        image: DecorationImage(
                                            colorFilter: filter,
                                            opacity: _shadow,
                                            filterQuality: FilterQuality.high,
                                            fit: BoxFit.cover,
                                            image: CachedNetworkImageProvider(widget.data.hits[index].largeImageUrl,)
                                        )
                                    ),

                                  );}
                            ),

                      Align(
                        alignment: Alignment.center,
                        child: Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Opacity(opacity: .1,
                                  child: Padding(
                                      padding: EdgeInsets.all(4) ,
                                      child: ClipRRect(
                                          borderRadius: BorderRadius.circular(17),
                                          child: Container(

                                              child: Image.asset("assets/header.png", height: 220,))))),
                              // Text(
                              //   "www.namazvaxti.org",
                              //   textAlign: TextAlign.center,
                              //   style: _initStyle.copyWith(
                              //     shadows: [Shadow(color: pickerColor, )],
                              //     fontSize: 17, color: pickerColor,
                              //   ),),
                            ],
                          ),
                        ),
                      ),

                      Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Text(
                            "www.gozelislam.com",
                            textAlign: TextAlign.center,
                            style: _initStyle.copyWith(
                              shadows: [Shadow(color: pickerColor, )],
                              fontSize: 10, color: pickerColor,
                            ),),
                        ),
                      ),
                      Align(
                          alignment: Alignment.bottomLeft,
                          child: Opacity(opacity: 1,
                              child: Padding(
                                  padding: EdgeInsets.all(5) ,
                                  child: Image.asset("assets/google.png", height: 30,)))),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              box.read("nameOfCity") == null ? "${box.read("time")["1"]["cityOfName"]}" :
                              box.read("nameOfCity") == "Bakı"
                                  ? ("${box.read("time")["1"]["cityOfName"]}" == "Baku (Baki)")
                                  ? "Bakı"
                                  : "${box.read("time")["1"]["cityOfName"]}".split(' ')[0] : box.read("nameOfCity").toUpperCase(),
                              textAlign: TextAlign.center,
                              style: _initStyle.copyWith(
                                shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                fontSize: 18, color: pickerColor,
                                fontWeight:  FontWeight.bold,
                              ),),
                            Text(
                              "üçün namaz vaxtı",
                              textAlign: TextAlign.center,
                              style: _initStyle.copyWith(
                            shadows: [Shadow(color: pickerColor, )],
                          fontSize: 10, color: pickerColor,
                        ),),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text(
                                    weekday[DateTime.parse("${zor['${Jiffy.now().dayOfYear}']['baseTime']["todayDate"]}").weekday - 1].toString(),
                                    textAlign: TextAlign.center,
                                    style: _initStyle.copyWith(
                                      shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                      fontSize: 16, color: pickerColor,
                                      fontWeight: FontWeight.normal,
                                        fontFamily: GoogleFonts.poppins().fontFamily
                                    ),),
                                ),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        Jiffy.now().date.toString(),
                                        textAlign: TextAlign.center,
                                        style: _initStyle.copyWith(
                                          shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                          fontSize: 40, color: pickerColor,
                                          fontWeight: FontWeight.normal,
                                            fontFamily: GoogleFonts.jost().fontFamily

                                        ),),
                                      Text(
                                        "${zor['${Jiffy.now().dayOfYear}']['baseTime']["todayHijrahDate"]}".replaceAll("E", "Ə").toLowerCase(),
                                        textAlign: TextAlign.center,
                                        style: _initStyle.copyWith(
                                          shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                          fontSize: 17, color: pickerColor,
                                          fontFamily: GoogleFonts.jost().fontFamily

                                        ),),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                       "${months[DateTime.parse("${zor['${Jiffy.now().dayOfYear}']['baseTime']["todayDate"]}").month - 1]}",
                                    textAlign: TextAlign.center,
                                    style: _initStyle.copyWith(
                                      shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                      fontSize: 16, color: pickerColor,
                                      fontWeight: FontWeight.normal,
                                        fontFamily: GoogleFonts.poppins().fontFamily

                                    ),),
                                ),
                              ],
                            ),
                           SizedBox(height: 10,),
                           Padding(
                             padding: const EdgeInsets.symmetric(horizontal: 10),
                             child: Column(
                               mainAxisSize: MainAxisSize.max,
                               children: [
                                 Padding(
                                   padding: const EdgeInsets.symmetric(horizontal: 110),
                                   child: Column(
                                     children: [
                                       Row(
                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                         children: [
                                           Text(
                                             "İmsaq".toUpperCase(),
                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                               fontSize: 17, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                             ),),
                                           Text(
                                             zor['${Jiffy.now().dayOfYear}']['baseTime']['imsaq'].toUpperCase(),
                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                               fontSize: 19, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                             ),),

                                         ],
                                       ),
                                       Row(
                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                         children: [
                                           Text(
                                             "Sübh".toUpperCase(),
                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                               fontSize: 17, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                             ),),
                                           Text(
                                               zor['${Jiffy.now().dayOfYear}']['baseTime']['sabah'].toUpperCase(),
                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                               fontSize: 19, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                             ),),

                                         ],
                                       ),
                                       Row(
                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                         children: [
                                           Text(
                                       "GÜNƏŞ",
                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                               fontSize: 17, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                             ),),
                                           Text(
                                             zor['${Jiffy.now().dayOfYear}']['baseTime']['gunes'].toUpperCase(),
                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                               fontSize: 19, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                             ),),

                                         ],
                                       ),
                                       Row(
                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                         children: [
                                           Text(
                                             "zöhr".toUpperCase(),
                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                               fontSize: 17, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                             ),),
                                           Text(
                                             zor['${Jiffy.now().dayOfYear}']['baseTime']['gunorta'].toUpperCase(),                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                               fontSize: 19, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                             ),),

                                         ],
                                       ),
                                       Row(
                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                         children: [
                                           Text(
                                             "əsr".toUpperCase(),
                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                               fontSize: 17, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                             ),),
                                           Text(
                                             zor['${Jiffy.now().dayOfYear}']['baseTime']['ikindi'].toUpperCase(),
                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                               fontSize: 19, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                             ),),

                                         ],
                                       ),
                                       Row(
                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                         children: [
                                           Text(
                                             "axşam".toUpperCase(),
                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                               fontSize: 17, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                             ),),
                                           Text(
                                             zor['${Jiffy.now().dayOfYear}']['baseTime']['axsam'].toUpperCase(),
                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                               fontSize: 19, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                             ),),

                                         ],
                                       ),
                                       Row(
                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                         children: [
                                           Text(
                                             "İşa".toUpperCase(),
                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               fontSize: 17, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],

                                             ),),
                                           Text(
                                             zor['${Jiffy.now().dayOfYear}']['baseTime']['yatsi'].toUpperCase(),
                                             textAlign: TextAlign.center,
                                             style: _initStyle.copyWith(
                                               shadows: [Shadow(color: pickerColor, blurRadius: _blur,   offset: Offset(0.5, 0.0),  )],
                                               fontSize: 19, color: pickerColor,
                                               fontWeight: FontWeight.normal,
                                             ),),

                                         ],
                                       ),
                                       Divider(color: pickerColor,)
                                     ],
                                   ),
                                 ),
                                 SizedBox(height: 0,),
                                 AutoSizeText(
                                  widget.text,
                                   maxLines: 5,
                                   minFontSize: 8,
                                   maxFontSize: 17,
                                   textAlign: TextAlign.center,
                                   style: _initStyle.copyWith(
                                     shadows: [Shadow(color: Colors.black, blurRadius: _blur,   offset: Offset(0.4, 0.0),  )],
                                      color: pickerColor,
                                     fontFamily: GoogleFonts.quicksand().fontFamily
                                   ),),

                               ],
                             ),
                           )


                          ],
                        ),
                      ),

                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _openControlsSheet,
                        icon: const Icon(Icons.tune_rounded),
                        label: const Text("Düzəliş"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ],
          ),
        ),
        if (_isLoading)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black.withOpacity(.35),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
          ),
      ],
    ),
    );
  }



  _showModalSheetFilter(){
    showModalBottomSheet(
        context: context,
        builder: (builder){
          return StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return Stack(
                  children: [
                    Container(
                      padding: EdgeInsets.only(top: 20),
                      decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(20)
                      ),
                      child: ColorPicker(
                        pickerColor: pickerColorFilter,
                        onColorChanged: changeColorFilter,
                        pickerAreaBorderRadius: BorderRadius.circular(10),

                      ),

                    ),
                    Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Container(
                          height: 6,
                          width: MediaQuery.of(context).size.width/9.5,
                          decoration: BoxDecoration(
                            color: Colors.red.shade300,
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                    )

                  ],
                );}
          );
        }
    );
  }


  _showModalSheet(){
    showModalBottomSheet(
        context: context,
        builder: (builder){
          return StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return Stack(
                  children: [
                    Container(
                      padding: EdgeInsets.only(top: 20),
                      decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(20)
                      ),
                      child: ColorPicker(
                        pickerColor: pickerColor,
                        onColorChanged: changeColor,
                        pickerAreaBorderRadius: BorderRadius.circular(10),

                      ),

                    ),
                    Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Container(
                          height: 6,
                          width: MediaQuery.of(context).size.width/9.5,
                          decoration: BoxDecoration(
                            color: Colors.red.shade300,
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                    )

                  ],
                );}
          );
        }
    );
  }


  // _selectFont(){
  //   showModalBottomSheet(
  //       context: context,
  //       builder: (builder){
  //         return StatefulBuilder(
  //             builder: (BuildContext context, StateSetter setStatse) {
  //               return Stack(
  //                 children: [
  //                   Container(
  //                     padding: EdgeInsets.only(top: 20),
  //                     decoration: BoxDecoration(
  //                         color: Colors.red.shade100,
  //                         borderRadius: BorderRadius.circular(20)
  //                     ),
  //                     child: ListView.builder(
  //                       itemCount: _fontList.length,
  //                         itemBuilder: (context, index){
  //                       return  ListTile(
  //                           onTap: (){
  //                           setState(() {
  //                             _initStyle = _fontList[index];
  //                           });
  //                           },
  //                           leading: Icon(Icons.font_download_outlined, color: Colors.red,),
  //                           title: Text(widget.text, maxLines: 1 , style: _fontList[index],),
  //                           subtitle: Text(_fontList[index].fontFamily.toString(),),
  //                           trailing:  Icon(Icons.chevron_right, color: Colors.red),
  //                       );
  //                     })
  //
  //                   ),
  //                   Align(
  //                     alignment: Alignment.topCenter,
  //                     child: Padding(
  //                       padding: const EdgeInsets.all(4.0),
  //                       child: Container(
  //                         height: 6,
  //                         width: MediaQuery.of(context).size.width/9.5,
  //                         decoration: BoxDecoration(
  //                           color: Colors.red.shade300,
  //                           borderRadius: BorderRadius.circular(30),
  //                         ),
  //                       ),
  //                     ),
  //                   )
  //
  //                 ],
  //               );}
  //         );
  //       }
  //   );
  // }

  var _isLoading = false;

}