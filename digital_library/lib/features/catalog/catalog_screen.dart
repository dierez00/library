import 'package:flutter/material.dart';

import '../../core/api.dart';
import '../../shared/widgets/refreshable_record_list.dart';
import 'book_card.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    required this.api,
    required this.isAdmin,
    required this.busy,
    required this.reloadVersion,
    required this.onEditBook,
    required this.onLoanRequested,
    required this.runAction,
  });

  final Api api;
  final bool isAdmin;
  final bool busy;
  final int reloadVersion;
  final ValueChanged<Map<String, dynamic>> onEditBook;
  final VoidCallback onLoanRequested;
  final Future<void> Function(Future<void> Function()) runAction;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _loadBooks() async {
    final api = widget.api;
    final token = api.token;
    final books = <Map<String, dynamic>>[];
    var lastPage = 1;

    // Fetch all pages so local search can match every book.
    for (var page = 1;
        page <= lastPage && mounted && api.token == token;
        page++) {
      final response = await api.call('GET', '/books?page=$page&perPage=100');
      books.addAll((response['data'] as List).cast<Map<String, dynamic>>());
      lastPage = response['meta']['lastPage'] as int;
    }
    return books;
  }

  void _updateQuery(String value) {
    setState(() => _query = value.trim().toLowerCase());
  }

  bool _matches(Map<String, dynamic> book) {
    return _query.isEmpty ||
        (book['title']?.toString().toLowerCase().contains(_query) ?? false) ||
        (book['author']?.toString().toLowerCase().contains(_query) ?? false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _search,
          onChanged: _updateQuery,
          decoration: InputDecoration(
            labelText: 'Search catalog by title or author',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear catalog search',
                    onPressed: () {
                      _search.clear();
                      _updateQuery('');
                    },
                    icon: const Icon(Icons.clear),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: RefreshableRecordList<Map<String, dynamic>>(
            load: _loadBooks,
            reloadVersion: widget.reloadVersion,
            emptyMessage: 'The catalog is empty.',
            noMatchesMessage: 'No books match your search.',
            filter: _matches,
            itemBuilder: (context, book, refresh) => BookCard(
              book: book,
              actions: TextButton(
                onPressed: widget.busy
                    ? null
                    : () {
                        if (widget.isAdmin) {
                          widget.onEditBook(book);
                        } else {
                          widget.runAction(() async {
                            await widget.api.call('POST', '/loans', {
                              'bookId': book['id'],
                            });
                            if (mounted) widget.onLoanRequested();
                          });
                        }
                      },
                child: Text(widget.isAdmin ? 'Edit' : 'Request loan'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
