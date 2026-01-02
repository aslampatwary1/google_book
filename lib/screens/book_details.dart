import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:google_book/models/data_models.dart';
import 'package:google_book/widgets/my_app_bar.dart';

class BookDetails extends StatefulWidget {
  final String bookUrl;
  const BookDetails({super.key, required this.bookUrl});

  @override
  State<BookDetails> createState() => _BookDetailsState();
}

class _BookDetailsState extends State<BookDetails> {
  Future<Items>? futureResponse;
  String get bookUrl => widget.bookUrl;

  @override
  void initState() {
    super.initState();
    futureResponse = _getApiData();
  }

  Future<Items> _getApiData() async {
    final url = Uri.parse(bookUrl);

    try {
      var response = await http.get(url);
      if (response.statusCode == 200) {
        return Items.fromJson(jsonDecode(response.body));
      }
      throw Exception(
        'Api Response Error. Status Code: ${response.statusCode}',
      );
    } catch (e) {
      throw Exception('API error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(title: 'Book Details'),
      body: FutureBuilder(
        future: futureResponse,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.only(top: 100),
              child: Center(
                child: Text(
                  'Something went wrong: ${snapshot.error.toString()}',
                ),
              ),
            );
          }

          var book = snapshot.data?.volumeInfo;
          if (book == null) {
            return Center(child: Text('Book Details Not Found'));
          }

          return Padding(
            padding: const EdgeInsets.only(
              top: 20,
              left: 15,
              right: 15,
              bottom: 20,
            ),
            child: Column(
              children: [
                Center(
                  child: Image.network(
                    book.imageLinks?.extraLarge ??
                        book.imageLinks?.large ??
                        book.imageLinks?.medium ??
                        book.imageLinks?.small ??
                        book.imageLinks?.thumbnail ??
                        book.imageLinks?.smallThumbnail ??
                        'https://picsum.photos/250?image=9',
                    height: 300,
                    width: 400,
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(15),
                  child: Column(
                    children: [
                      Text(
                        book.title!,
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(book.authors?.join(', ') ?? ''),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(book.description ?? ''),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
