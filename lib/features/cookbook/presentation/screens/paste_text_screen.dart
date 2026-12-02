import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../application/open_recipe_editor.dart';
import '../../application/recipe_draft_controller.dart';
import '../widgets/screen_back_leading.dart';

class PasteTextScreen extends ConsumerStatefulWidget {
  const PasteTextScreen({super.key});

  @override
  ConsumerState<PasteTextScreen> createState() => _PasteTextScreenState();
}

class _PasteTextScreenState extends ConsumerState<PasteTextScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final value = await Clipboard.getData(Clipboard.kTextPlain);
    if (value?.text != null) _controller.text = value!.text!;
  }

  void _convert() {
    final sourceUrl = ref.read(recipeDraftProvider).sourceUrl;
    ref
        .read(recipeDraftProvider.notifier)
        .startFromText(_controller.text, sourceUrl: sourceUrl);
    openRecipeEditor(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.background,
    appBar: AppBar(
      leadingWidth: ScreenBackLeading.width,
      leading: const ScreenBackLeading(),
      title: const Text('Paste text'),
    ),
    body: Padding(
      padding: const EdgeInsets.all(AppDimensions.screenHorizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton.icon(
            onPressed: _paste,
            icon: const Icon(Icons.content_paste),
            label: const Text('Paste from clipboard'),
          ),
          const SizedBox(height: AppSpacing.element),
          Expanded(
            child: TextField(
              controller: _controller,
              expands: true,
              minLines: null,
              maxLines: null,
              textAlignVertical: TextAlignVertical.top,
              decoration: const InputDecoration(
                hintText: 'Paste the recipe text here',
                alignLabelWithHint: true,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.element),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: _convert,
              child: const Text('Convert to recipe'),
            ),
          ),
        ],
      ),
    ),
  );
}
