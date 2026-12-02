import 'package:flutter/material.dart';

import '../../../../core/widgets/sheet_title_row.dart';
import '../../../cookbook/presentation/widgets/pill_button.dart';

/// Sheet content for naming a new collection. Pops the name. Show it with
/// showCraveSheet.
class NewCollectionSheet extends StatefulWidget {
  const NewCollectionSheet({super.key});

  @override
  State<NewCollectionSheet> createState() => _NewCollectionSheetState();
}

class _NewCollectionSheetState extends State<NewCollectionSheet> {
  final TextEditingController _controller = TextEditingController();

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
      SheetTitleRow(title: 'New collection'),
      const SizedBox(height: 14),
      TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Collection name'),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 14),
      PillButton(
        label: 'Create',
        onPressed: _controller.text.trim().isEmpty
            ? null
            : () => Navigator.pop(context, _controller.text.trim()),
      ),
    ],
  );
}
