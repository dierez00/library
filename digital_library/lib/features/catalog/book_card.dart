import 'package:flutter/material.dart';

import '../../shared/widgets/record_card.dart';

class BookCard extends StatelessWidget {
  const BookCard({
    super.key,
    required this.book,
    this.actions,
  });

  final Map<String, dynamic> book;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final cover = book['cover_url'] ?? book['coverUrl'];

    return RecordCard(
      title: book['title'].toString(),
      subtitle: book['author'].toString(),
      leading: SizedBox(
        width: 64,
        height: 96,
        child: cover == null
            ? const Icon(Icons.menu_book, size: 40)
            : Image.network(
                cover.toString(),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.menu_book),
              ),
      ),
      actions: actions,
    );
  }
}
