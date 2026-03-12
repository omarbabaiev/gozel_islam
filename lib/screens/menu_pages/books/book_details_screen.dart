import 'dart:io';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../constants.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_support/file_support.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class BookDetailsScreen extends StatefulWidget {
  final String hero;
  final String image;
  final String orederLink;
  final String linkDownload;
  final String bookName;
  final String author;
  final String description;
  final String price;

  BookDetailsScreen(this.image, this.orederLink, this.linkDownload, this.bookName, this.author, this.description, this.hero, this.price);

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  bool _isDownloaded = false;
  bool _isDownloading = false;
  final _box = GetStorage();

  @override
  void initState() {
    super.initState();
    _checkIfDownloaded();
  }

  Future<void> _checkIfDownloaded() async {
    try {
      if (Platform.isAndroid) {
        final directory = await getExternalStorageDirectory();
        if (directory != null) {
          final downloadPath = '/storage/emulated/0/Download/${widget.bookName}.pdf';
          final file = File(downloadPath);
          if (await file.exists()) {
            setState(() {
              _isDownloaded = true;
            });
            return;
          }
        }
      }
      // Alternatif kontrol - GetStorage'dan
      final savedPath = _box.read('book_${widget.bookName}');
      if (savedPath != null) {
        final file = File(savedPath);
        if (await file.exists()) {
          setState(() {
            _isDownloaded = true;
          });
        }
      }
    } catch (e) {
      print("Error checking download: $e");
    }
  }

  void _launchUrl(String patha) async {
    if (!await launch(Uri.parse(patha).toString(), forceSafariVC: true, forceWebView: false )) throw 'Could not launch $patha';
  }

  Future<void> _openBookExternally() async {
    try {
      await launchUrl(
        Uri.parse(widget.linkDownload),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Kitab açıla bilmədi: $e", style: GoogleFonts.alata()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 3,
        centerTitle: true,
        backgroundColor: appBarColor,
        title: Text("Kitab haqqında məlumat", style: GoogleFonts.arimaMadurai(color: Colors.white, fontWeight: FontWeight.bold, ),),

      ),
      body: Center(
        child: ListView(
          children: [
            Animate(
              effects: [FadeEffect()],
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(40)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.cyan.shade600, Colors.green.shade600],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.cyan.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Hero(
                        tag: widget.hero,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: FadeInImage(
                              height: 160,
                              width: 120,
                              fit: BoxFit.cover,
                              placeholder: const AssetImage("assets/header.png"),
                              image: AssetImage(widget.image),
                            ),
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          SizedBox(
                            width: 200,
                            child: Hero(
                              tag: "title_${widget.hero}",
                              child: Material(
                                color: Colors.transparent,
                                child: Text(
                                  widget.bookName,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.arimaMadurai(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(color: Colors.black26, blurRadius: 3),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.author,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.arimaMadurai(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            height: 45,
                            width: 140,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.red.shade600, Colors.red.shade400],
                              ),
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.red.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                "${widget.price} AZN",
                                style: GoogleFonts.alata(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                _launchUrl("https://form.jotform.com/200363853004445");
                              },
                              borderRadius: BorderRadius.circular(15),
                              child: Container(
                                height: 45,
                                width: 140,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Colors.green.shade600, Colors.green.shade400],
                                  ),
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.green.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Sifariş ver",
                                        style: GoogleFonts.alata(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 20),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 10,),
                          _isDownloaded
                              ? Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: _openBookExternally,
                                    borderRadius: BorderRadius.circular(15),
                                    child: Container(
                                      height: 45,
                                      width: 140,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [Colors.green.shade600, Colors.green.shade400],
                                        ),
                                        borderRadius: BorderRadius.circular(15),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.green.withOpacity(0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.check_circle, color: Colors.white, size: 20),
                                            const SizedBox(width: 6),
                                            Text(
                                              "Oxu",
                                              style: GoogleFonts.alata(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: _isDownloading ? null : () async {
                                      setState(() {
                                        _isDownloading = true;
                                      });

                                      try {
                                        // Doğrudan doğru path'e indir
                                        File? finalFile;
                                        
                                        if (Platform.isAndroid) {
                                          // Android için doğru Downloads path'i
                                          final downloadPath = '/storage/emulated/0/Download/${widget.bookName}.pdf';
                                          final targetFile = File(downloadPath);
                                          
                                          // Eğer dosya zaten varsa kullan
                                          if (await targetFile.exists()) {
                                            finalFile = targetFile;
                                          } else {
                                            // HTTP ile indir ve doğru yere kaydet
                                            try {
                                              final response = await http.get(Uri.parse(widget.linkDownload));
                                              
                                              if (response.statusCode == 200) {
                                                await targetFile.writeAsBytes(response.bodyBytes);
                                                finalFile = targetFile;
                                              } else {
                                                throw Exception("HTTP xətası: ${response.statusCode}");
                                              }
                                            } catch (e) {
                                              // Alternatif: FileSupport ile dene
                                              try {
                                                File? file = await FileSupport().downloadFileInDownloadFolderAndroid(
                                                  url: widget.linkDownload,
                                                  filename: widget.bookName,
                                                  extension: ".pdf",
                                                  progress: (p) {},
                                                );
                                                
                                                if (file != null) {
                                                  String filePath = file.path;
                                                  // Path kontrolü ve düzeltme
                                                  if (filePath.startsWith('/') && 
                                                      !filePath.startsWith('/storage') && 
                                                      !filePath.startsWith('/data') &&
                                                      !filePath.startsWith('/sdcard')) {
                                                    // Yanlış path, doğru yere kopyala
                                                    if (await file.exists()) {
                                                      await file.copy(downloadPath);
                                                      finalFile = targetFile;
                                                    } else if (await targetFile.exists()) {
                                                      finalFile = targetFile;
                                                    } else {
                                                      throw Exception("Fayl yüklənə bilmədi");
                                                    }
                                                  } else if (await file.exists()) {
                                                    finalFile = file;
                                                  }
                                                }
                                              } catch (e2) {
                                                throw Exception("Fayl yüklənə bilmədi: $e2");
                                              }
                                            }
                                          }
                                        } else {
                                          throw Exception("Yalnız Android dəstəklənir");
                                        }
                                        
                                        // Final kontrol
                                        if (finalFile != null && await finalFile.exists()) {
                                          _box.write('book_${widget.bookName}', finalFile.path);
                                          setState(() {
                                            _isDownloaded = true;
                                            _isDownloading = false;
                                          });

                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              shape: const StadiumBorder(),
                                              backgroundColor: Colors.green.shade600,
                                              behavior: SnackBarBehavior.floating,
                                              duration: const Duration(seconds: 4),
                                              content: Text(
                                                "Yüklənmə bitdi",
                                                style: GoogleFonts.alata(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              action: SnackBarAction(
                                                label: "Kitaba keç",
                                                textColor: Colors.white,
                                                onPressed: _openBookExternally,
                                              ),
                                            ),
                                          );
                                        } else {
                                          throw Exception("Fayl yüklənə bilmədi - fayl tapılmadı");
                                        }
                                      } catch (e) {
                                        setState(() {
                                          _isDownloading = false;
                                        });
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            shape: const StadiumBorder(),
                                            backgroundColor: Colors.red.shade600,
                                            behavior: SnackBarBehavior.floating,
                                            duration: const Duration(seconds: 4),
                                            content: Text(
                                              "Xəta: ${e.toString().replaceAll('Exception: ', '')}",
                                              style: GoogleFonts.alata(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(15),
                                    child: Container(
                                      height: 45,
                                      width: 140,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: _isDownloading
                                              ? [Colors.grey.shade400, Colors.grey.shade300]
                                              : [Colors.red.shade600, Colors.red.shade400],
                                        ),
                                        borderRadius: BorderRadius.circular(15),
                                        boxShadow: [
                                          BoxShadow(
                                            color: (_isDownloading ? Colors.grey : Colors.red).withOpacity(0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                                        child: _isDownloading
                                            ? Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  const SizedBox(
                                                    width: 20,
                                                    height: 20,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 2.5,
                                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Text(
                                                    "Yüklənir...",
                                                    style: GoogleFonts.alata(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    "Yüklə",
                                                    style: GoogleFonts.alata(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  const Icon(Icons.download, color: Colors.white, size: 20),
                                                ],
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 20,),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Text("Kitab sifarişi", style: GoogleFonts.alata(fontSize: 20, color: appBarColor, fontWeight: FontWeight.bold), textAlign: TextAlign.justify, ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [appBarColor.shade50, appBarColor.shade100],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.shopping_cart_outlined, color: Colors.green.shade700),
                        ),
                        title: Text("Sifariş xətti", style: GoogleFonts.alata(fontWeight: FontWeight.bold)),
                        subtitle: Text("+994 55 233 70 70", style: GoogleFonts.alata(color: Colors.grey.shade700)),
                      ),
                      const Divider(),
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.check_circle, color: Colors.green.shade700),
                        ),
                        title: Text("Çatdırılma 1 gün ərzində", style: GoogleFonts.alata()),
                      ),
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.check_circle, color: Colors.green.shade700),
                        ),
                        title: Text("Yerindəcə ödəmə", style: GoogleFonts.alata()),
                      ),
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.check_circle, color: Colors.green.shade700),
                        ),
                        title: Text("Online Sifariş", style: GoogleFonts.alata()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Text("Kitab haqqında", style: GoogleFonts.alata(fontSize: 20, color: appBarColor, fontWeight: FontWeight.bold), textAlign: TextAlign.justify, ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [appBarColor.shade50, appBarColor.shade100],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    widget.description,
                    style: GoogleFonts.alata(
                      fontSize: 18,
                      height: 1.6,
                      color: Colors.grey.shade800,
                    ),
                    textAlign: TextAlign.justify,
                  ),
                ),
              ),
            ),





            SizedBox(height: 50,)

          ],
        ),
      ),
    );
  }
}



