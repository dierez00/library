import 'package:flutter/material.dart';

class RefreshableRecordList<T> extends StatefulWidget {
  const RefreshableRecordList({
    super.key,
    required this.load,
    required this.itemBuilder,
    required this.emptyMessage,
    this.filter,
    this.noMatchesMessage,
    this.reloadVersion,
  });

  final Future<List<T>> Function() load;
  final Widget Function(BuildContext, T, Future<void> Function()) itemBuilder;
  final String emptyMessage;
  final bool Function(T)? filter;
  final String? noMatchesMessage;
  final int? reloadVersion;

  @override
  State<RefreshableRecordList<T>> createState() =>
      _RefreshableRecordListState<T>();
}

class _RefreshableRecordListState<T> extends State<RefreshableRecordList<T>> {
  List<T>? _records;
  String? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void didUpdateWidget(covariant RefreshableRecordList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadVersion != widget.reloadVersion) {
      _refresh();
    }
  }

  Future<void> _refresh() async {
    final request = ++_request;
    if (_error != null) {
      setState(() => _error = null);
    }

    try {
      final records = await widget.load();
      if (mounted && request == _request) {
        setState(() => _records = records);
      }
    } catch (error) {
      if (mounted && request == _request) {
        setState(() {
          _records = null;
          _error = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final records = _records;
    final filter = widget.filter;
    final visible = filter == null ? records : records?.where(filter).toList();

    return RefreshIndicator(
      onRefresh: _refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (_error case final error?)
            _stateMessage(
              context,
              'Unable to load records.',
              details: error,
            )
          else if (records == null)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (records.isEmpty)
            _stateMessage(context, widget.emptyMessage)
          else if (visible!.isEmpty)
            _stateMessage(
              context,
              widget.noMatchesMessage ?? widget.emptyMessage,
            )
          else
            SliverList.builder(
              itemCount: visible.length,
              itemBuilder: (context, index) =>
                  widget.itemBuilder(context, visible[index], _refresh),
            ),
        ],
      ),
    );
  }

  Widget _stateMessage(
    BuildContext context,
    String message, {
    String? details,
  }) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            if (details != null)
              Text(
                details,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _refresh, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
