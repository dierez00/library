import 'package:flutter/material.dart';

import '../../core/api.dart';
import '../../shared/widgets/refreshable_record_list.dart';
import 'book_card.dart';

class ExternalSearchScreen extends StatelessWidget {
  const ExternalSearchScreen({
    super.key,
    required this.api,
    required this.query,
    required this.isAdmin,
    required this.busy,
    required this.onBookImported,
    required this.runAction,
  });

  final Api api;
  final String query;
  final bool isAdmin;
  final bool busy;
  final VoidCallback onBookImported;
  final Future<void> Function(Future<void> Function()) runAction;

  Future<List<Map<String, dynamic>>> _search() async {
    final encodedQuery = Uri.encodeQueryComponent(query);
    final results =
        await api.call('GET', '/external-books/search?q=$encodedQuery');
    return (results as List).cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshableRecordList<Map<String, dynamic>>(
      load: _search,
      emptyMessage: 'No books found in Open Library.',
      itemBuilder: (context, book, refresh) => BookCard(
        book: book,
        actions: isAdmin
            ? TextButton(
                onPressed: busy
                    ? null
                    : () => runAction(() async {
                          await api.call('POST', '/books/import', {
                            'key': book['key'],
                            'copies': 1,
                          });
                          onBookImported();
                        }),
                child: const Text('Import one copy'),
              )
            : null,
      ),
    );
  }
}
