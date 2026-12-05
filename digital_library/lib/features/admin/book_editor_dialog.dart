import 'package:flutter/material.dart';

class BookEditorDialog extends StatefulWidget {
  const BookEditorDialog({super.key, this.book});

  final Map<String, dynamic>? book;

  @override
  State<BookEditorDialog> createState() => _BookEditorDialogState();
}

class _BookEditorDialogState extends State<BookEditorDialog> {
  late final _title = TextEditingController(
    text: widget.book?['title']?.toString(),
  );
  late final _author = TextEditingController(
    text: widget.book?['author']?.toString(),
  );
  late final _copies = TextEditingController(
    text: widget.book?['copies']?.toString() ?? '1',
  );

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _copies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Book details'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          TextField(
            controller: _author,
            decoration: const InputDecoration(labelText: 'Author'),
          ),
          TextField(
            controller: _copies,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Copies'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, {
            'title': _title.text,
            'author': _author.text,
            'copies': int.tryParse(_copies.text) ?? 0,
          }),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
