import 'package:digital_library/core/api.dart';
import 'package:digital_library/features/library_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('catalog filters every page locally by title or author',
      (tester) async {
    final api = _DemoApi((method, path) {
      return switch (path) {
        '/books?page=1&perPage=100' => _page([_hobbit], lastPage: 2),
        '/books?page=2&perPage=100' => _page([_anansi], lastPage: 2),
        _ => throw StateError('Unexpected request: $method $path'),
      };
    });
    await _signIn(tester, api);
    final search = find.widgetWithText(
      TextField,
      'Search catalog by title or author',
    );

    await tester.enterText(search, '  HOBbit  ');
    await tester.pumpAndSettle();
    expect(find.text('The Hobbit'), findsOneWidget);
    expect(find.text('Anansi Boys'), findsNothing);

    await tester.enterText(search, 'gAiMan');
    await tester.pumpAndSettle();
    expect(find.text('The Hobbit'), findsNothing);
    expect(find.text('Anansi Boys'), findsOneWidget);
    expect(api.bookRequests, 2);

    await _pullToRefresh(tester);
    expect(api.bookRequests, 4);
    expect(find.text('Anansi Boys'), findsOneWidget);
    expect(find.text('The Hobbit'), findsNothing);

    await tester.enterText(search, 'a missing book');
    await tester.pumpAndSettle();
    expect(find.text('No books match your search.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear catalog search'));
    await tester.pumpAndSettle();
    expect(find.text('The Hobbit'), findsOneWidget);
    expect(find.text('Anansi Boys'), findsOneWidget);
    expect(api.bookRequests, 4);
  });

  testWidgets('catalog retry recovers from errors and an empty catalog',
      (tester) async {
    var loads = 0;
    final api = _DemoApi((method, path) {
      expect(path, '/books?page=1&perPage=100');
      loads++;
      if (loads == 1) throw Exception('Service unavailable');
      return _page(loads == 2 ? [] : [_hobbit], lastPage: 1);
    });
    await _signIn(tester, api);

    expect(find.text('Unable to load records.'), findsOneWidget);
    expect(find.text('Exception: Service unavailable'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('The catalog is empty.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('The Hobbit'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  for (final (tab, endpoint, emptyMessage, isAdmin) in [
    ('History', '/loans/me', 'You have no loan history yet.', false),
    ('Requests', '/loans', 'There are no loan requests yet.', true),
  ]) {
    testWidgets('$tab reloads an empty list and retries a failed refresh',
        (tester) async {
      var loads = 0;
      final api = _DemoApi((method, path) {
        if (path.startsWith('/books?')) return _page([], lastPage: 1);
        expect(path, endpoint);
        loads++;
        if (loads == 1) return [];
        if (loads == 2) throw Exception('Service unavailable');
        return [
          {'id': 1, 'title': 'The Hobbit', 'status': 'pending'},
        ];
      }, isAdmin: isAdmin);
      await _signIn(tester, api);
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();

      expect(find.text(emptyMessage), findsOneWidget);
      await _pullToRefresh(tester);
      expect(find.text('Unable to load records.'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('The Hobbit'), findsOneWidget);
      expect(find.text('pending'), findsOneWidget);
      expect(find.text('Approve'), isAdmin ? findsOneWidget : findsNothing);
      expect(loads, 3);
    });
  }

  testWidgets('Open Library retry repeats the submitted search',
      (tester) async {
    var loads = 0;
    final api = _DemoApi((method, path) {
      if (path.startsWith('/books?')) return _page([], lastPage: 1);
      expect(path, '/external-books/search?q=the+hobbit');
      loads++;
      if (loads == 1) throw Exception('Book provider unavailable');
      return [_hobbit];
    });
    await _signIn(tester, api);
    final search = find.widgetWithText(TextField, 'Search Open Library');
    await tester.enterText(search, 'the hobbit');
    await tester.tap(find.byTooltip('Search Open Library'));
    await tester.pumpAndSettle();

    expect(find.text('Unable to load records.'), findsOneWidget);
    await tester.enterText(search, 'unsubmitted query');
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('The Hobbit'), findsOneWidget);
    expect(loads, 2);
  });
}

const _hobbit = {'id': 1, 'title': 'The Hobbit', 'author': 'J. R. R. Tolkien'};
const _anansi = {'id': 2, 'title': 'Anansi Boys', 'author': 'Neil Gaiman'};

Map<String, dynamic> _page(List<Map<String, dynamic>> books,
        {required int lastPage}) =>
    {
      'data': books,
      'meta': {'lastPage': lastPage},
    };

Future<void> _signIn(WidgetTester tester, Api api) async {
  await tester.pumpWidget(MaterialApp(home: LibraryPage(api: api)));
  await tester.tap(find.text('Sign in'));
  await tester.pumpAndSettle();
}

Future<void> _pullToRefresh(WidgetTester tester) async {
  await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
  await tester.pumpAndSettle();
}

class _DemoApi extends Api {
  _DemoApi(this.respond, {this.isAdmin = false});

  final Object? Function(String method, String path) respond;
  final bool isAdmin;
  int bookRequests = 0;

  @override
  Future<dynamic> call(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    if (path == '/auth/login') return {'token': 'test-token'};
    if (path == '/users/me') {
      return {
        'full_name': 'Demo Reader',
        'role': isAdmin ? 'admin' : 'student',
      };
    }
    if (path.startsWith('/books?')) bookRequests++;
    return respond(method, path);
  }
}
