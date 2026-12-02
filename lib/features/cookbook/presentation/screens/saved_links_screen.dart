import '../../../../core/widgets/crave_snack_bar.dart';
import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/saved_links_controller.dart';
import '../../application/recipe_draft_controller.dart';
import '../widgets/screen_back_leading.dart';

/// A small library for recipe URLs saved on this device.
class SavedLinksScreen extends ConsumerWidget {
  const SavedLinksScreen({super.key});

  Future<void> _open(BuildContext context, String link) async {
    final uri = Uri.tryParse(link);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(craveSnackBar(content: Text("Couldn't open this link.")));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links = ref.watch(savedLinksProvider);
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        leadingWidth: ScreenBackLeading.width,
        leading: const ScreenBackLeading(),
        title: const Text('Saved links'),
      ),
      body: links.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(savedLinksProvider),
            child: const Text('Couldn’t load saved links. Try again.'),
          ),
        ),
        data: (items) => items.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.large),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bookmark_border,
                        size: 44,
                        color: context.colors.textSecondary,
                      ),
                      const SizedBox(height: AppSpacing.element),
                      Text(
                        'No saved links yet',
                        style: AppTypography.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.compact),
                      Text(
                        'Links you save from Add Recipe will show up here.',
                        textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.element),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.compact),
                itemBuilder: (context, index) {
                  final link = items[index];
                  final host = Uri.tryParse(link)?.host ?? link;
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.link),
                      title: Text(
                        host,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        link,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => _open(context, link),
                      trailing: PopupMenuButton<String>(
                        tooltip: 'Link options',
                        onSelected: (action) async {
                          if (action == 'copy') {
                            await Clipboard.setData(ClipboardData(text: link));
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              craveSnackBar(content: Text('Link copied')),
                            );
                          } else if (action == 'convert') {
                            ref
                                .read(recipeDraftProvider.notifier)
                                .startFromUrl(link);
                            Navigator.of(
                              context,
                            ).pushNamed('/cookbook/paste-link');
                          } else if (action == 'remove') {
                            await ref
                                .read(savedLinksProvider.notifier)
                                .remove(link);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'convert',
                            child: Text('Convert'),
                          ),
                          PopupMenuItem(
                            value: 'copy',
                            child: Text('Copy link'),
                          ),
                          PopupMenuItem(value: 'remove', child: Text('Remove')),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
