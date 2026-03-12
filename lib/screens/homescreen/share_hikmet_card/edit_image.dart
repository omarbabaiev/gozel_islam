import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

import '../../../Constants.dart';
import 'image_model.dart';

enum _PosterPreset {
  story,
  square,
  post,
}

extension on _PosterPreset {
  String get label {
    switch (this) {
      case _PosterPreset.story:
        return "Hekayə";
      case _PosterPreset.square:
        return "Kvadrat";
      case _PosterPreset.post:
        return "Paylaşım";
    }
  }

  double get aspectRatio {
    switch (this) {
      case _PosterPreset.story:
        return 9 / 16;
      case _PosterPreset.square:
        return 1;
      case _PosterPreset.post:
        return 4 / 5;
    }
  }

  int get exportSize {
    // Paket tek bir "size" bekliyor; burada max kenarı veriyoruz.
    switch (this) {
      case _PosterPreset.story:
        return 1920;
      case _PosterPreset.square:
        return 1080;
      case _PosterPreset.post:
        return 1350;
    }
  }
}

class EditImage extends StatefulWidget {
  final int index;
  final String text;
  final String link;
  final String hero;
  final double height;
  final int size;
  final ImageModel data;

  const EditImage(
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
  State<EditImage> createState() => _EditImageState();
}

class _EditImageState extends State<EditImage> {
  final GlobalKey previewContainer = GlobalKey();
  Color pickerColor = Color(0xffffffff);
  Color currentColor = Color(0xff443a49);

// ValueChanged<Color> callback
  void changeColor(Color color) {
    setState(() => pickerColor = color);
  }
  Color pickerColorFilter = Color(0xffffffff);
  double _shadow = 0.5;

  double _fontSize = 18;
  double _blur = 0;
  Offset offset = Offset.zero; // center-relative translate
  var _initStyle = GoogleFonts.poppins();
  _PosterPreset _preset = _PosterPreset.square;
  TextAlign _textAlign = TextAlign.center;
  double _scrimOpacity = 0.35;
  late int _currentIndex;
  Size? _posterLogicalSize;

  void _resetTextPosition() {
    setState(() {
      offset = Offset(0, 80);
    });
  }

  Future<void> _sharePosterImage() async {
    try {
      setState(() => _isLoading = true);

      // Bir frame bekleyelim ki repaint boundary güncel olsun.
      await Future<void>.delayed(const Duration(milliseconds: 16));

      final renderObject = previewContainer.currentContext?.findRenderObject();
      final boundary = renderObject is RenderRepaintBoundary ? renderObject : null;
      if (boundary == null) {
        throw StateError("Poster hazır deyil (boundary tapılmadı).");
      }

      final logical = _posterLogicalSize;
      final maxSide = logical == null
          ? null
          : math.max(logical.width, logical.height).clamp(1, double.infinity);

      final pixelRatio = maxSide == null
          ? 3.0
          : (_preset.exportSize / maxSide).clamp(1.0, 6.0);

      final uiImage = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await uiImage.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError("Poster şəkli alınmadı.");
      }

      final Uint8List bytes = byteData.buffer.asUint8List();
      final now = DateTime.now().millisecondsSinceEpoch;

      await Share.shareXFiles(
        [
          XFile.fromData(
            bytes,
            mimeType: "image/png",
            name: "hikmet_$now.png",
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
                            _resetTextPosition();
                          },
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Minimal: sadece gerekli kontroller
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.contrast_rounded, color: Colors.red),
                      title: Text("Mətn fonu", style: GoogleFonts.alatsi()),
                      trailing: SizedBox(
                        width: 160,
                        child: Slider(
                          value: _scrimOpacity,
                          min: 0,
                          max: 0.7,
                          onChanged: (v) {
                            setState(() => _scrimOpacity = v);
                            setSheetState(() {});
                          },
                        ),
                      ),
                    ),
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
                      leading: const Icon(Icons.text_fields_rounded, color: Colors.red),
                      title: Text("Mətn ölçüsü", style: GoogleFonts.alatsi()),
                      trailing: SizedBox(
                        width: 160,
                        child: Slider(
                          value: _fontSize,
                          min: 12,
                          max: 34,
                          onChanged: (v) {
                            setState(() => _fontSize = v);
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
                              _showModalSheet(); // text color
                            },
                            icon: const Icon(Icons.format_color_text_rounded),
                            label: const Text("Mətn rəngi"),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _showModalSheetFilter(); // bg filter
                            },
                            icon: const Icon(Icons.filter_alt_rounded),
                            label: const Text("Filtr"),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _selectFont();
                            },
                            icon: const Icon(Icons.font_download_outlined),
                            label: const Text("Şrift"),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                _bold = !_bold;
                              });
                              setSheetState(() {});
                            },
                            icon: const Icon(Icons.format_bold_rounded),
                            label: Text(_bold ? "Qalın: Açıq" : "Qalın: Bağlı"),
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
  void initState() {
    _currentIndex = widget.index;
    offset = Offset(0, 80);
    // TODO: implement initState
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton.icon(
              icon: Icon(Icons.share, color: Colors.white70,),
              onPressed: () async{
            await _sharePosterImage();
          },
              label:  Text("Paylaş", style: GoogleFonts.poppins(fontSize: 20 , fontWeight: FontWeight.bold, color: Colors.white )))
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
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: Row(
                children: [
                  Expanded(
                    child: ToggleButtons(
                      isSelected: [
                        _preset == _PosterPreset.story,
                        _preset == _PosterPreset.square,
                        _preset == _PosterPreset.post,
                      ],
                      onPressed: (i) {
                        setState(() {
                          _preset = _PosterPreset.values[i];
                          offset = Offset(0, 80);
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      constraints: const BoxConstraints(minHeight: 36),
                      children: _PosterPreset.values
                          .map(
                            (p) => Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(p.label),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    tooltip: "Sıfırla",
                    onPressed: () {
                      setState(() {
                        _resetTextPosition();
                      });
                    },
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                  IconButton(
                    tooltip: "Qalın",
                    onPressed: () {
                      setState(() {
                        _bold = !_bold;
                      });
                    },
                    icon: Icon(
                      Icons.format_bold_rounded,
                      color: _bold ? appBarColor : null,
                    ),
                  ),
                  IconButton(
                    tooltip: "Düzləndirmə",
                    onPressed: () {
                      setState(() {
                        _textAlign = _textAlign == TextAlign.center
                            ? TextAlign.left
                            : _textAlign == TextAlign.left
                                ? TextAlign.right
                                : TextAlign.center;
                      });
                    },
                    icon: const Icon(Icons.format_align_center_rounded),
                  ),
                ],
              ),
            ),
            RepaintBoundary(
              key: previewContainer,
              child: SizedBox(
                height: (size.height * 0.42).clamp(320, 520).toDouble(),
                child: Hero(
                  tag: widget.hero,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: _preset.aspectRatio,
                      child: ClipRect(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            _posterLogicalSize = Size(
                              constraints.maxWidth,
                              constraints.maxHeight,
                            );

                            final maxDx = constraints.maxWidth / 2 - 16;
                            final maxDy = constraints.maxHeight / 2 - 16;

                            return Stack(
                              children: [
                                Positioned.fill(
                                  child: Swiper(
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

                                      return DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: Colors.black,
                                          image: DecorationImage(
                                            colorFilter: filter,
                                            opacity: _shadow,
                                            filterQuality: FilterQuality.high,
                                            fit: BoxFit.cover,
                                            image: CachedNetworkImageProvider(
                                              widget.data.hits[index].largeImageUrl,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),

                                // Hafif okunabilirlik katmanı
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.black.withOpacity(0.05),
                                            Colors.black.withOpacity(0.12),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                // Brand
                                Positioned(
                                  left: 10,
                                  bottom: 10,
                                  child: Opacity(
                                    opacity: 0.95,
                                    child: Image.asset("assets/google.png", height: 26),
                                  ),
                                ),

                                // Metin + logo (center, translate ile)
                                Align(
                                  alignment: Alignment.center,
                                  child: Transform.translate(
                                    offset: offset,
                                    child: GestureDetector(
                                      onPanUpdate: (details) {
                                        setState(() {
                                          offset = Offset(
                                            (offset.dx + details.delta.dx).clamp(-maxDx, maxDx).toDouble(),
                                            (offset.dy + details.delta.dy).clamp(-maxDy, maxDy).toDouble(),
                                          );
                                        });
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxWidth: constraints.maxWidth - 32,
                                          ),
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(_scrimOpacity),
                                              borderRadius: BorderRadius.circular(16),
                                              border: Border.all(
                                                color: Colors.white.withOpacity(0.10),
                                                width: 1,
                                              ),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  ClipRRect(
                                                    borderRadius: BorderRadius.circular(12),
                                                    child: Image.asset("assets/logi.png", height: 42),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  AutoSizeText(
                                                    widget.text.toString(),
                                                    textAlign: _textAlign,
                                                    maxLines: 10,
                                                    minFontSize: 12,
                                                    stepGranularity: 1,
                                                    style: _initStyle.copyWith(
                                                      height: 1.25,
                                                      shadows: [
                                                        Shadow(color: Colors.black54, blurRadius: _blur),
                                                      ],
                                                      fontSize: _fontSize,
                                                      color: pickerColor,
                                                      fontWeight: _bold ? FontWeight.w700 : FontWeight.w400,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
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


  _selectFont(){
    showModalBottomSheet(
        context: context,
        builder: (builder){
          return StatefulBuilder(
              builder: (BuildContext context, StateSetter setStatse) {
                return Stack(
                  children: [
                    Container(
                      padding: EdgeInsets.only(top: 20),
                      decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(20)
                      ),
                      child: ListView.builder(
                        itemCount: _fontList.length,
                          itemBuilder: (context, index){
                        return  ListTile(
                            onTap: (){
                            setState(() {
                              _initStyle = _fontList[index];
                            });
                            },
                            leading: Icon(Icons.font_download_outlined, color: Colors.red,),
                            title: Text(widget.text, maxLines: 1 , style: _fontList[index],),
                            subtitle: Text(_fontList[index].fontFamily.toString(),),
                            trailing:  Icon(Icons.chevron_right, color: Colors.red),
                        );
                      })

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
  void changeColorFilter(Color color) {
    setState(() => pickerColorFilter = color);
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


  var _bold = true;
  var _isLoading = false;
  var _fontList = [
    GoogleFonts.roboto(),
    GoogleFonts.openSans(),
    GoogleFonts.poppins(),
    GoogleFonts.robotoCondensed(),
    GoogleFonts.inter(),
    GoogleFonts.robotoSlab(),
    GoogleFonts.nunito(),
    GoogleFonts.playfairDisplay(),
    GoogleFonts.kanit(),
    GoogleFonts.josefinSans(),
    GoogleFonts.libreBaskerville(),
    GoogleFonts.noticiaText(),
    GoogleFonts.spaceMono(),
    GoogleFonts.lexendDeca(),
    GoogleFonts.arima(),
  ];
}