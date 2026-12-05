import 'package:flutter/material.dart';

import '../../core/api.dart';
import '../../shared/widgets/record_card.dart';
import '../../shared/widgets/refreshable_record_list.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key, required this.api});

  final Api api;

  Future<List<Map<String, dynamic>>> _loadUsers() async {
    final users = await api.call('GET', '/users');
    return (users as List).cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshableRecordList<Map<String, dynamic>>(
      load: _loadUsers,
      emptyMessage: 'There are no users to display.',
      itemBuilder: (context, user, refresh) => RecordCard(
        title: user['full_name'].toString(),
        subtitle: user['email'].toString(),
      ),
    );
  }
}
