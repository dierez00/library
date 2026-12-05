import 'package:flutter/material.dart';

import '../../core/api.dart';
import '../../shared/widgets/record_card.dart';
import '../../shared/widgets/refreshable_record_list.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.api});

  final Api api;

  Future<List<Map<String, dynamic>>> _loadOverview() async {
    final summary = await api.call('GET', '/dashboard');
    return summary == null ? [] : [Map<String, dynamic>.from(summary)];
  }

  @override
  Widget build(BuildContext context) {
    return RefreshableRecordList<Map<String, dynamic>>(
      load: _loadOverview,
      emptyMessage: 'There are no statistics to display.',
      itemBuilder: (context, summary, refresh) => RecordCard(
        title: 'Overview',
        subtitle: summary.toString(),
      ),
    );
  }
}
