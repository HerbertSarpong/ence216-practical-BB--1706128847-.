class Book {
  final int? id;
  final String title;
  final String author;
  final String category;
  final int year;

  const Book({
    this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.year,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'category': category,
      'year': year,
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'],
      title: map['title'],
      author: map['author'],
      category: map['category'],
      year: map['year'],
    );
  }
}
