import 'package:flutter/material.dart';

import '../core/api.dart';
import 'admin/book_editor_dialog.dart';
import 'admin/dashboard_screen.dart';
import 'admin/users_screen.dart';
import 'auth/auth_screen.dart';
import 'catalog/catalog_screen.dart';
import 'catalog/external_search_screen.dart';
import 'loans/history_screen.dart';
import 'loans/requests_screen.dart';

enum _Section {
  catalog('Catalog'),
  history('History'),
  requests('Requests'),
  users('Users'),
  dashboard('Dashboard'),
  externalSearch('External search');

  const _Section(this.label);

  final String label;
}

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.api});

  final Api api;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final _externalSearch = TextEditingController();
  Map<String, dynamic>? _user;
  _Section _section = _Section.catalog;
  String _externalQuery = '';
  String? _actionError;
  bool _busy = false;
  int _sectionVersion = 0;

  bool get _isAdmin => _user?['role'] == 'admin';

  @override
  void dispose() {
    _externalSearch.dispose();
    super.dispose();
  }

  Future<void> _runAction(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _actionError = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _actionError = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open(_Section section) {
    if (!mounted) return;
    setState(() {
      _sectionVersion++;
      _section = section;
      _actionError = null;
    });
  }

  void _searchOpenLibrary() {
    if (_busy) return;
    setState(() {
      _externalQuery = _externalSearch.text;
      _section = _Section.externalSearch;
      _sectionVersion++;
      _actionError = null;
    });
  }

  Future<void> _logout() => _runAction(() async {
        await widget.api.call('POST', '/auth/logout');
        if (!mounted) return;
        widget.api.token = null;
        _externalSearch.clear();
        setState(() {
          _user = null;
          _section = _Section.catalog;
        });
      });

  Future<void> _editBook([Map<String, dynamic>? book]) async {
    final details = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => BookEditorDialog(book: book),
    );
    if (!mounted || details == null) return;

    await _runAction(() async {
      final api = widget.api;
      if (book == null) {
        await api.call('POST', '/books', details);
      } else {
        await api.call('PATCH', '/books/${book['id']}', details);
      }
      _open(_Section.catalog);
    });
  }

  Widget _sectionBody() {
    final api = widget.api;
    return switch (_section) {
      _Section.catalog => CatalogScreen(
          api: api,
          isAdmin: _isAdmin,
          busy: _busy,
          reloadVersion: _sectionVersion,
          onEditBook: _editBook,
          onLoanRequested: () => _open(_Section.history),
          runAction: _runAction,
        ),
      _Section.history => HistoryScreen(api: api),
      _Section.requests => RequestsScreen(
          api: api,
          busy: _busy,
          runAction: _runAction,
        ),
      _Section.users => UsersScreen(api: api),
      _Section.dashboard => DashboardScreen(api: api),
      _Section.externalSearch => ExternalSearchScreen(
          api: api,
          query: _externalQuery,
          isAdmin: _isAdmin,
          busy: _busy,
          onBookImported: () => _open(_Section.catalog),
          runAction: _runAction,
        ),
    };
  }

  Widget _signedInBody() {
    final sections = [
      _Section.catalog,
      _Section.history,
      if (_isAdmin) ...[_Section.requests, _Section.users, _Section.dashboard],
    ];

    return Column(
      children: [
        if (_busy) const LinearProgressIndicator(),
        if (_actionError case final error?)
          Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Welcome, ${_user!['full_name']}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final section in sections)
              ChoiceChip(
                label: Text(section.label),
                selected: _section == section,
                onSelected: _busy ? null : (_) => _open(section),
              ),
            if (_isAdmin)
              ActionChip(
                label: const Text('Add book'),
                onPressed: _busy ? null : _editBook,
              ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _externalSearch,
                decoration: const InputDecoration(
                  labelText: 'Search Open Library',
                ),
                onSubmitted: (_) => _searchOpenLibrary(),
              ),
            ),
            IconButton(
              tooltip: 'Search Open Library',
              onPressed: _busy ? null : _searchOpenLibrary,
              icon: const Icon(Icons.search),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: KeyedSubtree(
            key: _section == _Section.catalog
                ? const ValueKey(_Section.catalog)
                : ValueKey(_sectionVersion),
            child: _sectionBody(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Library'),
        actions: [
          if (_user != null)
            IconButton(
              tooltip: 'Sign out',
              onPressed: _busy ? null : _logout,
              icon: const Icon(Icons.logout),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _user == null
                  ? AuthScreen(
                      api: widget.api,
                      onSignedIn: (user) => setState(() => _user = user),
                    )
                  : _signedInBody(),
            ),
          ),
        ),
      ),
    );
  }
}
