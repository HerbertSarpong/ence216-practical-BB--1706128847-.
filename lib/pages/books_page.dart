import 'package:flutter/material.dart';

import 'package:booknest_library/database/database_helper.dart';
import 'package:booknest_library/models/book.dart';

class BooksPage extends StatefulWidget {
  const BooksPage({super.key});

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  final DatabaseHelper db = DatabaseHelper.instance;

  List<Book> books = [];
  List<Book> filteredBooks = [];
  bool loading = true;

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadBooks();
    searchController.addListener(searchBooks);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadBooks() async {
    final data = await db.getBooks();

    if (!mounted) return;

    setState(() {
      books = data;
      filteredBooks = data;
      loading = false;
    });
  }

  void searchBooks() {
    final keyword = searchController.text.toLowerCase();

    setState(() {
      filteredBooks = books.where((book) {
        return book.title.toLowerCase().contains(keyword);
      }).toList();
    });
  }

  Future<void> deleteBook(int id) async {
    await db.deleteBook(id);
    await loadBooks();
  }

  Future<void> showBookForm({Book? book}) async {
    final result = await showDialog<Book>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(book == null ? 'Add Book' : 'Edit Book'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [Text('Book form will be added here soon.')],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      await loadBooks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library Books'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.bar_chart),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showBookForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search by title',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : filteredBooks.isEmpty
                ? const Center(child: Text('No books found.'))
                : ListView.builder(
                    itemCount: filteredBooks.length,
                    itemBuilder: (context, index) {
                      final book = filteredBooks[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: Text(book.title),
                          subtitle: Text('${book.author} • ${book.category} • ${book.year}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => showBookForm(book: book),
                                icon: const Icon(Icons.edit),
                              ),
                              IconButton(
                                onPressed: () => deleteBook(book.id!),
                                icon: const Icon(Icons.delete),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
