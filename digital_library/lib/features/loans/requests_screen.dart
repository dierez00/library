import 'package:flutter/material.dart';

import '../../core/api.dart';
import '../../shared/widgets/refreshable_record_list.dart';
import 'loan_card.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({
    super.key,
    required this.api,
    required this.busy,
    required this.runAction,
  });

  final Api api;
  final bool busy;
  final Future<void> Function(Future<void> Function()) runAction;

  Future<List<Map<String, dynamic>>> _loadRequests() async {
    final loans = await api.call('GET', '/loans');
    return (loans as List).cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshableRecordList<Map<String, dynamic>>(
      load: _loadRequests,
      emptyMessage: 'There are no loan requests yet.',
      itemBuilder: (context, loan, refresh) {
        final id = loan['id'];

        TextButton action(String label, String method, String operation) {
          return TextButton(
            onPressed: busy
                ? null
                : () => runAction(() async {
                      await api.call(method, '/loans/$id/$operation');
                      await refresh();
                    }),
            child: Text(label),
          );
        }

        return LoanCard(
          loan: loan,
          actions: switch (loan['status']) {
            'pending' => Wrap(
                children: [
                  action('Approve', 'PATCH', 'approve'),
                  action('Reject', 'PATCH', 'reject'),
                ],
              ),
            'approved' => action('Register return', 'POST', 'return'),
            _ => null,
          },
        );
      },
    );
  }
}
