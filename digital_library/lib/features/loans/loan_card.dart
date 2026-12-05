import 'package:flutter/material.dart';

import '../../shared/widgets/record_card.dart';

class LoanCard extends StatelessWidget {
  const LoanCard({
    super.key,
    required this.loan,
    this.actions,
  });

  final Map<String, dynamic> loan;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    return RecordCard(
      title: loan['title'].toString(),
      subtitle: loan['status'].toString(),
      actions: actions,
    );
  }
}
