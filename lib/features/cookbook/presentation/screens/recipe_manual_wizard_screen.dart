import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/recipe_draft_controller.dart';
import '../widgets/recipe_data.dart';
import '../../../collections/presentation/screens/collections_screen.dart';
import '../widgets/recipe_wizard_components.dart';
import '../widgets/recipe_wizard_theme.dart';

class RecipeManualWizardScreen extends ConsumerStatefulWidget {
  const RecipeManualWizardScreen({super.key});

  @override
  ConsumerState<RecipeManualWizardScreen> createState() =>
      _RecipeManualWizardScreenState();
}

class _IngredientDraft {
  _IngredientDraft({String amount = '', String name = ''})
    : amount = TextEditingController(text: amount),
      name = TextEditingController(text: name);

  final TextEditingController amount;
  final TextEditingController name;

  void dispose() {
    amount.dispose();
    name.dispose();
  }
}

class _MethodDraft {
  _MethodDraft({String text = ''})
    : id = DateTime.now().microsecondsSinceEpoch.toString(),
      text = TextEditingController(text: text);

  final String id;
  final TextEditingController text;
  final FocusNode focusNode = FocusNode();
  int? timerMinutes;

  void dispose() {
    text.dispose();
    focusNode.dispose();
  }
}

class _TimerDialogResult {
  const _TimerDialogResult.set(this.minutes) : remove = false;
  const _TimerDialogResult.remove() : minutes = null, remove = true;

  final int? minutes;
  final bool remove;
}

class _TimerDialog extends StatefulWidget {
  const _TimerDialog({this.initialMinutes});

  final int? initialMinutes;

  @override
  State<_TimerDialog> createState() => _TimerDialogState();
}

class _TimerDialogState extends State<_TimerDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialMinutes?.toString() ?? '',
  );

  int? _positiveInteger(String value) {
    final result = int.tryParse(value.trim());
    return result != null && result > 0 ? result : null;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add a timer'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Minutes'),
    ),
    actions: [
      if (widget.initialMinutes != null)
        TextButton(
          onPressed: () =>
              Navigator.pop(context, const _TimerDialogResult.remove()),
          child: const Text('Remove timer'),
        ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          final minutes = _positiveInteger(_controller.text);
          if (minutes != null) {
            Navigator.pop(context, _TimerDialogResult.set(minutes));
          }
        },
        child: const Text('Save timer'),
      ),
    ],
  );
}

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({
    required this.ingredientName,
    required this.initialAmount,
  });

  final String ingredientName;
  final String initialAmount;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialAmount,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Set the ${widget.ingredientName} amount'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(hintText: 'e.g. 200 g'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text),
        child: const Text('Save amount'),
      ),
    ],
  );
}

class _RecipeManualWizardScreenState
    extends ConsumerState<RecipeManualWizardScreen> {
  final _title = TextEditingController();
  final _category = TextEditingController();
  final _minutes = TextEditingController();
  final _picker = ImagePicker();
  final _ingredients = <_IngredientDraft>[_IngredientDraft()];
  final _method = <_MethodDraft>[_MethodDraft()];
  XFile? _photo;
  int _step = 0;
  int? _yieldCount;
  String _yieldUnit = 'portions';
  bool _saving = false;
  bool _keepInitialPhoto = true;
  late RecipeDraft _draft;
  late Recipe _initialRecipe;

  static const _stepNames = [
    'Recipe',
    'Method',
    'Yield',
    'Review',
    'Cover photo',
  ];
  static const _yieldUnits = ['portions', 'batches', 'items'];

  @override
  void initState() {
    super.initState();
    _draft = ref.read(recipeDraftProvider);
    _initialRecipe = _draft.toRecipe();
    _populateRecipe(_initialRecipe);
  }

  void _populateRecipe(Recipe recipe) {
    _title.text = recipe.title;
    _category.text = recipe.category ?? '';
    _minutes.text = recipe.durationMinutes?.toString() ?? '';
    _yieldCount = recipe.portions;
    _yieldUnit = _yieldUnits.contains(recipe.yieldUnit)
        ? recipe.yieldUnit!
        : 'portions';

    for (final item in _ingredients) {
      item.dispose();
    }
    _ingredients
      ..clear()
      ..addAll(recipe.ingredients.map(_ingredientFromLine));
    if (_ingredients.isEmpty) _ingredients.add(_IngredientDraft());

    for (final item in _method) {
      item.dispose();
    }
    _method
      ..clear()
      ..addAll([
        for (var index = 0; index < recipe.method.length; index++)
          _MethodDraft(text: _cleanMethodStep(recipe.method[index]))
            ..timerMinutes = index < recipe.methodTimersMinutes.length
                ? recipe.methodTimersMinutes[index]
                : null,
      ]);
    if (_method.isEmpty) _method.add(_MethodDraft());
  }

  _IngredientDraft _ingredientFromLine(String source) {
    final line = source
        .replaceFirst(RegExp(r'^\s*(?:[-•*]|\d+[.)])\s*'), '')
        .trim();
    final match = RegExp(
      r'^((?:\d+\s+)?\d+(?:[.,]\d+)?(?:\s*/\s*\d+)?|[½¼¾⅓⅔])\s*(g|kg|mg|ml|l|tsp|tbsp|cups?|oz|lb|pinch|cloves?)?\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(line);
    if (match == null) return _IngredientDraft(name: line);
    final unit = match.group(2);
    return _IngredientDraft(
      amount: [match.group(1), ?unit].join(' '),
      name: match.group(3)!.trim(),
    );
  }

  String _cleanMethodStep(String source) => source
      .trim()
      .replaceFirst(
        RegExp(r'^(?:step\s*)?\d+[.)\-:]\s*', caseSensitive: false),
        '',
      )
      .trim();

  List<_IngredientDraft> get _namedIngredients =>
      _ingredients.where((item) => item.name.text.trim().isNotEmpty).toList();

  List<_IngredientDraft> get _missingAmounts => _namedIngredients
      .where((item) => item.amount.text.trim().isEmpty)
      .toList();

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final photo = await _picker.pickImage(
        source: source,
        imageQuality: 92,
        requestFullMetadata: false,
      );
      if (mounted && photo != null) {
        setState(() {
          _photo = photo;
          _keepInitialPhoto = false;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not add that photo. Try again.')),
        );
      }
    }
  }

  Future<String?> _savePhoto() async {
    final photo = _photo;
    if (photo == null) return null;
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory('${documents.path}/recipe_images');
    await directory.create(recursive: true);
    final extension = photo.name.contains('.')
        ? photo.name.substring(photo.name.lastIndexOf('.'))
        : '.jpg';
    return (await File(photo.path).copy(
      '${directory.path}/${DateTime.now().microsecondsSinceEpoch}$extension',
    )).path;
  }

  List<_MethodDraft> get _writtenSteps =>
      _method.where((step) => step.text.text.trim().isNotEmpty).toList();

  int? _positiveInteger(String value) {
    final result = int.tryParse(value.trim());
    return result != null && result > 0 ? result : null;
  }

  void _advance() {
    if (_step == 0 && _title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a recipe name to continue.')),
      );
      return;
    }
    if (_step == 0 &&
        _minutes.text.trim().isNotEmpty &&
        _positiveInteger(_minutes.text) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter the cooking time in whole minutes.'),
        ),
      );
      return;
    }
    if (_step == 2 && _yieldCount != null && _yieldCount! <= 0) return;
    _storeDraft();
    setState(() => _step++);
  }

  void _addIngredient() => setState(() => _ingredients.add(_IngredientDraft()));

  void _removeIngredient(_IngredientDraft item) {
    if (_ingredients.length == 1) {
      item.amount.clear();
      item.name.clear();
      setState(() {});
      return;
    }
    setState(() => _ingredients.remove(item));
    item.dispose();
  }

  void _addMethodStep() {
    if (_method.isNotEmpty && _method.last.text.text.trim().isEmpty) {
      _method.last.focusNode.requestFocus();
      return;
    }
    final step = _MethodDraft();
    setState(() => _method.add(step));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) step.focusNode.requestFocus();
    });
  }

  Future<void> _editTimer(_MethodDraft item) async {
    final result = await showDialog<_TimerDialogResult>(
      context: context,
      builder: (_) => _TimerDialog(initialMinutes: item.timerMinutes),
    );
    if (result != null && mounted) {
      setState(() => item.timerMinutes = result.remove ? null : result.minutes);
    }
  }

  Future<bool> _setMissingAmount(_IngredientDraft item) async {
    final amount = await showDialog<String>(
      context: context,
      builder: (_) => _AmountDialog(
        ingredientName: item.name.text.trim(),
        initialAmount: item.amount.text,
      ),
    );
    if (amount != null && mounted) {
      setState(() => item.amount.text = amount.trim());
      return true;
    }
    return false;
  }

  Future<void> _reviewAction() async {
    final missing = _missingAmounts.firstOrNull;
    if (missing != null) {
      final updated = await _setMissingAmount(missing);
      if (!updated) return;
      if (_missingAmounts.isNotEmpty) return;
    }
    if (!mounted) return;
    _storeDraft();
    setState(() => _step = 4);
  }

  void _storeDraft() {
    _draft = RecipeDraft(
      title: _title.text.trim(),
      category: _category.text.trim(),
      durationMinutes: _positiveInteger(_minutes.text),
      ingredients: [
        for (final item in _namedIngredients)
          RecipeIngredientDraft(
            amount: item.amount.text.trim(),
            name: item.name.text.trim(),
          ),
      ],
      method: [
        for (final item in _writtenSteps)
          RecipeMethodDraft(
            text: item.text.text.trim(),
            timerMinutes: item.timerMinutes,
          ),
      ],
      portions: _yieldCount,
      yieldUnit: _yieldUnit,
      sourceUrl: _draft.sourceUrl,
      coverImagePath:
          _photo?.path ?? (_keepInitialPhoto ? _draft.coverImagePath : null),
      rawText: _draft.rawText,
    );
    ref.read(recipeDraftProvider.notifier).update(_draft);
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard this recipe?'),
        content: const Text('Your changes will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      ref.read(recipeDraftProvider.notifier).startBlank();
      Navigator.of(context).pop();
    }
  }

  Future<void> _save() async {
    if (_step != 4) return;
    if (_title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a recipe name before saving.')),
      );
      setState(() => _step = 0);
      return;
    }
    try {
      final savedRecipes = await ref.read(recipesProvider.future);
      final duplicate = savedRecipes
          .where(
            (recipe) =>
                recipe.title.trim().toLowerCase() ==
                _title.text.trim().toLowerCase(),
          )
          .firstOrNull;
      if (duplicate != null && mounted) {
        final action = await showDialog<String>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('You already saved this'),
            content: Text(duplicate.title),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, 'open'),
                child: const Text('Open saved recipe'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, 'copy'),
                child: const Text('Save a second copy'),
              ),
            ],
          ),
        );
        if (!mounted || action == null) return;
        if (action == 'open') {
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/recipe',
            (route) => route.isFirst,
            arguments: duplicate.id,
          );
          return;
        }
      }
    } catch (_) {
      // Continue to save if the local duplicate index cannot be read.
    }
    setState(() => _saving = true);
    try {
      _storeDraft();
      final recipe = _draft.toRecipe(imagePath: await _savePhoto());
      await saveRecipe(recipe, store: ref.read(recipeStoreProvider));
      ref.invalidate(recipesProvider);
      try {
        await ref
            .read(collectionsProvider.notifier)
            .addRecipeToMatchingCollection(recipe.category, recipe.id);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Recipe saved, but its collection could not be updated.',
              ),
            ),
          );
        }
      }
      if (mounted) {
        ref.read(recipeDraftProvider.notifier).startBlank();
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/recipe',
          (route) => route.isFirst,
          arguments: recipe.id,
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save this recipe. Try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _category.dispose();
    _minutes.dispose();
    for (final item in _ingredients) {
      item.dispose();
    }
    for (final item in _method) {
      item.dispose();
    }
    super.dispose();
  }

  Widget _recipeStep(BuildContext context) {
    final tokens = RecipeWizardTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_draft.rawText.isNotEmpty)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () =>
                  Clipboard.setData(ClipboardData(text: _draft.rawText)),
              icon: const Icon(Icons.content_copy),
              label: const Text('Copy original text'),
            ),
          ),
        TextField(
          controller: _title,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Recipe name'),
        ),
        const SizedBox(height: AppSpacing.element),
        TextField(
          controller: _minutes,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Minutes (optional)'),
        ),
        const SizedBox(height: AppSpacing.section),
        Text(
          'Ingredients',
          style: AppTypography.headlineSmall.copyWith(color: tokens.ink),
        ),
        const SizedBox(height: AppSpacing.compact),
        for (final ingredient in _ingredients) ...[
          Row(
            children: [
              SizedBox(
                width: 88,
                child: TextField(
                  controller: ingredient.amount,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Amount'),
                ),
              ),
              const SizedBox(width: AppSpacing.compact),
              Expanded(
                child: TextField(
                  controller: ingredient.name,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Ingredient'),
                ),
              ),
              IconButton(
                tooltip: 'Remove ingredient',
                onPressed: () => _removeIngredient(ingredient),
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xSmall),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _addIngredient,
            icon: const Icon(Icons.add),
            label: const Text('Add ingredient'),
          ),
        ),
      ],
    );
  }

  Widget _methodStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Builder(
        builder: (context) {
          final tokens = RecipeWizardTheme.of(context);
          return ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: _method.length,
            onReorderItem: (oldIndex, newIndex) {
              setState(() {
                final item = _method.removeAt(oldIndex);
                _method.insert(newIndex, item);
              });
            },
            itemBuilder: (context, index) {
              final step = _method[index];
              return Container(
                key: ValueKey(step.id),
                constraints: const BoxConstraints(
                  minHeight: RecipeWizardTheme.rowMinHeight,
                ),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: tokens.divider)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.row),
                      child: Text('${index + 1}', style: tokens.methodNumber),
                    ),
                    const SizedBox(width: AppSpacing.compact),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: step.text,
                            focusNode: step.focusNode,
                            minLines: 1,
                            maxLines: 5,
                            textCapitalization: TextCapitalization.sentences,
                            style: AppTypography.body.copyWith(
                              color: tokens.ink,
                            ),
                            decoration: InputDecoration(
                              filled: false,
                              hintText: 'Add a method step',
                              hintStyle: AppTypography.body.copyWith(
                                color: tokens.muted,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.small),
                          Material(
                            color: tokens.soft,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(AppRadius.pill),
                            ),
                            child: InkWell(
                              borderRadius: const BorderRadius.all(
                                Radius.circular(AppRadius.pill),
                              ),
                              onTap: () => _editTimer(step),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 44,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.medium,
                                    vertical: AppSpacing.small,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.schedule, size: 16),
                                      const SizedBox(width: AppSpacing.small),
                                      Flexible(
                                        child: Text(
                                          step.timerMinutes == null
                                              ? 'Add timer'
                                              : '${step.timerMinutes} min timer',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.bodyEmphasized
                                              .copyWith(
                                                color: tokens.ink,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ReorderableDragStartListener(
                      index: index,
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.medium),
                        child: Icon(Icons.drag_handle, color: tokens.muted),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: _addMethodStep,
          style: TextButton.styleFrom(
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 44),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Add step'),
        ),
      ),
      Container(
        margin: const EdgeInsets.only(top: AppSpacing.component),
        child: InfoNote(
          child: Text(
            'Add a timer to any step. It shows up in cooking mode.',
            style: AppTypography.body,
          ),
        ),
      ),
    ],
  );

  Widget _yieldStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      YieldSegmentedControl(
        values: _yieldUnits,
        selected: _yieldUnit,
        onSelected: (unit) => setState(() => _yieldUnit = unit),
      ),
      const SizedBox(height: AppSpacing.sectionLarge),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleIconButton(
            tooltip: 'Decrease yield',
            icon: Icons.remove,
            size: RecipeWizardTheme.yieldButtonSize,
            onPressed: _yieldCount == null
                ? null
                : () => setState(() {
                    _yieldCount = _yieldCount! <= 1 ? null : _yieldCount! - 1;
                  }),
          ),
          const SizedBox(width: AppSpacing.section),
          Column(
            children: [
              Builder(
                builder: (context) {
                  final tokens = RecipeWizardTheme.of(context);
                  return Text(
                    _yieldCount?.toString() ?? '—',
                    style: tokens.yieldNumber,
                  );
                },
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.section),
          CircleIconButton(
            tooltip: 'Increase yield',
            icon: Icons.add,
            size: RecipeWizardTheme.yieldButtonSize,
            onPressed: () =>
                setState(() => _yieldCount = (_yieldCount ?? 0) + 1),
          ),
        ],
      ),
      Builder(
        builder: (context) {
          final tokens = RecipeWizardTheme.of(context);
          return Text(
            _yieldCount == null ? 'not set' : _yieldUnit,
            textAlign: TextAlign.center,
            style: AppTypography.bodyEmphasized.copyWith(color: tokens.ink),
          );
        },
      ),
      const SizedBox(height: AppSpacing.sectionLarge),
      InfoNote(
        child: Text(
          'Saved per portion, so scaling stays simple. Your original stays on file.',
          style: AppTypography.body,
        ),
      ),
    ],
  );

  Widget _reviewStep() {
    final missing = _missingAmounts;
    final tokens = RecipeWizardTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_title.text.trim(), style: tokens.reviewTitle),
        if (missing.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.medium),
          InfoNote(
            child: Text(
              '${missing.length} ingredient${missing.length == 1 ? '' : 's'} ${missing.length == 1 ? 'has' : 'have'} no amount. You can save now and fix ${missing.length == 1 ? 'it' : 'them'} later.',
              style: AppTypography.body,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.medium),
        for (final item in _namedIngredients) ...[
          _reviewIngredientRow(item, tokens),
        ],
        if (_namedIngredients.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.element),
            child: Text(
              'Add ingredients on the Recipe step to review them here.',
              style: AppTypography.body.copyWith(color: tokens.muted),
            ),
          ),
      ],
    );
  }

  Widget _reviewIngredientRow(_IngredientDraft item, RecipeWizardTheme tokens) {
    final missing = item.amount.text.trim().isEmpty;
    return Container(
      constraints: const BoxConstraints(
        minHeight: RecipeWizardTheme.reviewRowMinHeight,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: tokens.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              item.name.text.trim(),
              style: AppTypography.body.copyWith(color: tokens.ink),
            ),
          ),
          if (missing)
            TextButton(
              onPressed: () => _setMissingAmount(item),
              style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
              child: Text(
                'Add amount',
                style: AppTypography.bodyEmphasized.copyWith(
                  color: tokens.brand,
                ),
              ),
            )
          else
            Text(
              item.amount.text.trim(),
              style: AppTypography.bodyEmphasized.copyWith(color: tokens.ink),
            ),
        ],
      ),
    );
  }

  Widget _reviewFooter() {
    final missing = _missingAmounts;
    final ingredientName = missing.isEmpty
        ? ''
        : _sentenceCase(missing.first.name.text.trim());
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.compact),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PillButton(
            label: 'Save now, fix later',
            onPressed: _saving
                ? null
                : () {
                    _storeDraft();
                    setState(() => _step = 4);
                  },
          ),
          if (missing.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.compact),
            PillButton(
              label: 'Set the $ingredientName amount',
              secondary: true,
              onPressed: _saving ? null : _reviewAction,
            ),
          ],
        ],
      ),
    );
  }

  String _sentenceCase(String value) =>
      value.isEmpty ? value : '${value[0].toLowerCase()}${value.substring(1)}';

  Widget _coverStep() {
    final initialRecipe = _initialRecipe;
    final showInitialPhoto =
        _keepInitialPhoto && initialRecipe.imagePath != null;
    final tokens = RecipeWizardTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(RecipeWizardTheme.imageRadius),
          child: AspectRatio(
            aspectRatio: .95,
            child: ColoredBox(
              color: tokens.soft,
              child: _photo != null
                  ? Image.file(
                      File(_photo!.path),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.broken_image_outlined,
                        color: tokens.muted,
                      ),
                    )
                  : showInitialPhoto
                  ? Image.file(
                      File(initialRecipe.imagePath!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.broken_image_outlined,
                        color: tokens.muted,
                      ),
                    )
                  : Center(
                      child: Icon(
                        Icons.add_photo_alternate_outlined,
                        color: tokens.brand,
                        size: 40,
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        Row(
          children: [
            Expanded(
              child: _photoAction(
                icon: Icons.camera_alt_outlined,
                label: 'Camera',
                onPressed: () => _pickPhoto(ImageSource.camera),
              ),
            ),
            Expanded(
              child: _photoAction(
                icon: Icons.photo_outlined,
                label: 'Library',
                onPressed: () => _pickPhoto(ImageSource.gallery),
              ),
            ),
            Expanded(
              child: _photoAction(
                icon: Icons.close,
                label: 'Remove',
                onPressed: _photo == null && !showInitialPhoto
                    ? null
                    : () => setState(() {
                        _photo = null;
                        _keepInitialPhoto = false;
                      }),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _photoAction({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
  }) => Column(
    children: [
      CircleIconButton(icon: icon, tooltip: label, onPressed: onPressed),
      const SizedBox(height: AppSpacing.xSmall),
      Builder(
        builder: (context) {
          final tokens = RecipeWizardTheme.of(context);
          return FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: AppTypography.body.copyWith(color: tokens.muted),
            ),
          );
        },
      ),
    ],
  );

  void _goBack() {
    if (_step == 0) {
      _confirmDiscard();
      return;
    }
    setState(() {
      _storeDraft();
      _step--;
    });
  }

  @override
  Widget build(BuildContext context) {
    final skip = _step == 4
        ? TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(44, 44),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: _saving
                ? null
                : () => setState(() {
                    _photo = null;
                    _keepInitialPhoto = false;
                    _storeDraft();
                  }),
            child: const Text('Skip'),
          )
        : null;
    final stage = switch (_step) {
      0 => _recipeStep(context),
      1 => _methodStep(),
      2 => _yieldStep(),
      3 => _reviewStep(),
      _ => _coverStep(),
    };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _goBack();
      },
      child: RecipeWizardScaffold(
        title: _step == 0 ? 'Recipe' : _stepNames[_step],
        step: _step + 1,
        stepName: _step == 4 ? 'Cover' : _stepNames[_step],
        onBack: _goBack,
        trailing: skip,
        content: stage,
        footer: _step == 3
            ? _reviewFooter()
            : PillButton(
                label: _step == 4
                    ? (_saving ? 'Saving…' : 'Save recipe')
                    : _step == 2
                    ? 'Continue'
                    : 'Next: ${_stepNames[_step + 1].toLowerCase()}',
                onPressed: _saving ? null : (_step == 4 ? _save : _advance),
              ),
      ),
    );
  }
}
