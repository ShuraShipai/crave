import 'package:flutter/material.dart';

import '../../../../core/theme/crave_colors.dart';

/// Plain warning that recipes live only on this phone.
class LocalDataNotice extends StatelessWidget {
  const LocalDataNotice({super.key});

  @override
  Widget build(BuildContext context) => Text(
    'Your recipes are saved only on this phone. '
    'If you delete the app, they will be deleted.',
    style: Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: context.colors.textSecondary),
  );
}
