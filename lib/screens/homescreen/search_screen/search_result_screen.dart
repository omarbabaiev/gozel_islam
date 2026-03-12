import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gozel/models/search_model.dart';
import 'package:gozel/service/search_service.dart';
import 'package:gozel/screens/menu_pages/dini_bilgiler/all_topics.dart';
import 'package:gozel/screens/menu_pages/dini_bilgiler/dini_bilgiler.dart';
import 'package:gozel/screens/menu_pages/dini_bilgiler/reader.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../Constants.dart';

class SearchPage extends StatefulWidget {
  final String text;

  SearchPage(this.text);

  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late Future<CustomSearchResponse> _searchResults;

  @override
  void initState() {
    super.initState();
    _searchResults = fetchSearchResults(widget.text);
  }

  void _performSearch(String query) {
    setState(() {
      _searchResults = fetchSearchResults(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
      AppBar(
        scrolledUnderElevation: 3,
        centerTitle: true,
        backgroundColor: appBarColor,
        title: Text(widget.text, style: GoogleFonts.arimaMadurai(color: Colors.white, fontWeight: FontWeight.bold, ),),
      ),
      body: FutureBuilder<CustomSearchResponse>(
        future: _searchResults,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: Lottie.asset("assets/progres.json", height: 100),);
          } else if (snapshot.hasError) {
            return Center(child: Padding(padding: const EdgeInsets.all(8.0),
              child: Text('İnternet bağlantınızı yoxlayın və bir daha sınayın', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20),),
            ));
          } else if (!snapshot.hasData || snapshot.data!.items.isEmpty) {
            return Center(child: Text('Axtarışınıza görə cavab tapılmadı', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20),));
          } else {
            return ListView.separated(
              padding: EdgeInsets.only(top: 20),
              itemCount: snapshot.data!.items.length,
              itemBuilder: (context, index) {
                final item = snapshot.data!.items[index];
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: appBarColor.shade300,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(.2),
                          blurRadius: 10,
                          offset: Offset(10, 15),
                        ),
                      ],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ListTile(
                        title: Text(item.title,  overflow: TextOverflow.ellipsis,  style: GoogleFonts.alata(color: Colors.white, fontWeight: FontWeight.bold)),
                        subtitle: Text(item.snippet, style: GoogleFonts.poppins(fontSize: 13, color: Colors.white.withOpacity(.9))),
                        onTap: (){
                          Get.to(()=>  snapshot.data!.items[index].link.contains(".html")
                              ? DiniReader(url: Uri.parse(snapshot.data!.items[index].link),)
                              : DiniBilgiler1Page( link: Uri.parse(snapshot.data!.items[index].link), bashliq: '',),
                            transition: Transition.cupertino
                          );

                        },
                      ),
                    ),
                  ),
                );
              }, separatorBuilder: (BuildContext context, int index) { return Divider(indent: 20,); },
            );
          }
        },
      ),
    );
  }


}

