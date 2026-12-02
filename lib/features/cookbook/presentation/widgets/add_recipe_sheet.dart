import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import 'add_recipe_method_row.dart';

/// The reference Add a recipe sheet with supported and future intake methods.
class AddRecipeSheet extends StatelessWidget {
  const AddRecipeSheet({
    required this.onPasteLink,
    required this.onScanPage,
    required this.onChooseScreenshot,
    this.onPasteText,
    required this.onWriteItYourself,
    super.key,
  });

  final VoidCallback onPasteLink;
  final VoidCallback onScanPage;
  final VoidCallback onChooseScreenshot;
  final VoidCallback? onPasteText;
  final VoidCallback onWriteItYourself;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 34 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.divider,
                borderRadius: const BorderRadius.all(Radius.circular(3)),
              ),
              child: const SizedBox(
                width: AppDimensions.grabberWidth,
                height: AppDimensions.grabberHeight,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
          Text(
            'Add a recipe',
            style: AppTypography.headlineLarge.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xSmall),
          AddRecipeMethodRow(
            icon: Icons.link,
            title: 'Paste a link',
            description: 'YouTube or a recipe website',
            onPressed: onPasteLink,
          ),
          const Divider(height: 1),
          AddRecipeMethodRow(
            icon: Icons.document_scanner_outlined,
            title: 'Scan a page',
            description: 'Handwritten or printed',
            onPressed: onScanPage,
          ),
          const Divider(height: 1),
          AddRecipeMethodRow(
            icon: Icons.image_outlined,
            title: 'Choose a screenshot',
            description: 'From your photos',
            onPressed: onChooseScreenshot,
          ),
          const Divider(height: 1),
          AddRecipeMethodRow(
            icon: Icons.content_paste_outlined,
            title: 'Paste text',
            description: 'From a message or notes app',
            onPressed: onPasteText,
          ),
          const Divider(height: 1),
          AddRecipeMethodRow(
            icon: Icons.edit_note_outlined,
            title: 'Write it yourself',
            description: 'Type ingredients and steps',
            onPressed: onWriteItYourself,
          ),
        ],
      ),
    );
  }
}
