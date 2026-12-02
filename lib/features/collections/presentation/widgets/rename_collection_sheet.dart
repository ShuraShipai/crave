import 'package:flutter/material.dart';

import '../../../../core/widgets/sheet_title_row.dart';
import '../../../cookbook/presentation/widgets/pill_button.dart';

/// Sheet content for renaming a collection. Pops the new name.
class RenameCollectionSheet extends StatefulWidget {
  const RenameCollectionSheet({required this.initialName, super.key});

  final String initialName;

  @override
  State<RenameCollectionSheet> createState() => _RenameCollectionSheetState();
}

class _RenameCollectionSheetState extends State<RenameCollectionSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SheetTitleRow(title: 'Rename collection'),
      const SizedBox(height: 14),
      TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Name'),
      ),
      const SizedBox(height: 14),
      PillButton(
        label: 'Save',
        onPressed: () => Navigator.pop(context, _controller.text.trim()),
      ),
    ],
  );
}
