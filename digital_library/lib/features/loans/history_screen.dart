import 'package:flutter/material.dart';

import '../../core/api.dart';
import '../../shared/widgets/refreshable_record_list.dart';
import 'loan_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.api});

  final Api api;

  Future<List<Map<String, dynamic>>> _loadHistory() async {
    final loans = await api.call('GET', '/loans/me');
    return (loans as List).cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshableRecordList<Map<String, dynamic>>(
      load: _loadHistory,
      emptyMessage: 'You have no loan history yet.',
      itemBuilder: (context, loan, refresh) => LoanCard(loan: loan),
    );
  }
}
