import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:google_book/screens/book_details.dart';
import 'package:google_book/widgets/my_app_bar.dart';
import 'package:google_book/models/data_models.dart';

class Books extends StatefulWidget {
  const Books({super.key});

  @override
  State<Books> createState() => _BooksState();
}

class _BooksState extends State<Books> {
  TextEditingController searchTextController = TextEditingController();
  Future<BookList>? futureResponse;

  Future<BookList> _getApiData() async {
    final url = Uri.parse(
      'https://www.googleapis.com/books/v1/volumes?q=${searchTextController.text}',
    );

    try {
      var response = await http.get(url);
      if (response.statusCode == 200) {
        return BookList.fromJson(jsonDecode(response.body));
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
      appBar: MyAppBar(title: 'Book List'),
      body: Column(
        children: [
          searchBox(),
          FutureBuilder(
            future: futureResponse,
            builder: (context, snapshot) {
              // 1️⃣ Search এখনো করা হয়নি
              if (futureResponse == null) {
                return Center(child: Text('Please type and search'));
              }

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

              var books = snapshot.data!.items;

              // 4️⃣ No result found
              if (books == null || books.isEmpty) {
                return Center(child: Text('No Books Found'));
              }

              return Expanded(
                child: ListView.builder(
                  itemCount: books.length,
                  itemBuilder: (BuildContext context, int index) {
                    var book = books[index].volumeInfo;

                    return ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              BookDetails(bookUrl: books[index].selfLink ?? ''),
                        ),
                      ),
                      leading: Image.network(
                        book?.imageLinks?.thumbnail ??
                            book?.imageLinks?.smallThumbnail ??
                            '',
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.broken_image),
                      ),
                      title: Text(
                        book?.title ?? '',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(book?.authors?.join(', ') ?? ''),
                      trailing: Icon(
                        Icons.favorite_rounded,
                        color: Colors.blue,
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Container searchBox() {
    return Container(
      decoration: BoxDecoration(color: Colors.tealAccent),
      padding: EdgeInsets.only(top: 10, bottom: 10, left: 15, right: 15),
      child: Row(
        children: [
          Expanded(child: TextField(controller: searchTextController)),
          IconButton(
            onPressed: () {
              setState(() {
                futureResponse = _getApiData();
              });
            },
            icon: Icon(Icons.search),
          ),
        ],
      ),
    );
  }
}
