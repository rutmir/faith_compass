import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../components/glass_card.dart';
import '../components/symbol_background.dart';
import '../constants/border_radius.dart';
import '../constants/spacing.dart';
import '../localization/app_localizations.dart';
import '../models/response.dart';
import '../providers/tts_provider.dart';
import '../services/advice_history_service.dart';
import '../themes/app_colors.dart';
import '../widgets/markdown_advice_widget.dart';

class AdviceViewScreen extends StatefulWidget {
  final Response item;

  const AdviceViewScreen({super.key, required this.item});

  @override
  AdviceViewScreenState createState() => AdviceViewScreenState();
}

class AdviceViewScreenState extends State<AdviceViewScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  // Method to confirm deletion of the advice item
  Future<void> _confirmDelete(BuildContext context) async {
    final localizations = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(localizations?.deleteConfirmationTitle ?? 'Delete Advice'),
        content: Text(
          localizations?.deleteConfirmationMessage ??
              'Are you sure you want to delete this advice?',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(localizations?.deleteConfirmationCancel ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(localizations?.deleteConfirmationDelete ?? 'Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Store the item for potential undo
      final deletedItem = widget.item;

      // Perform the deletion
      await AdviceHistoryService().deleteItemById(deletedItem.id);

      // Navigate back to the previous screen first
      if (context.mounted) {
        Navigator.of(context).pop({'deleted': true, 'item': deletedItem});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? warmStone : sanctuaryBrown;

    // Format the timestamp using intl
    final formattedDate = DateFormat.yMMMMd(
      localizations?.locale.languageCode ?? 'en',
    ).add_Hm().format(widget.item.createdAt);

    return PopScope(
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          final ttsProvider = context.read<TTSProvider>();
          if (ttsProvider.isPlaying) {
            await ttsProvider.stop();
          }
        }
      },
      child: GestureDetector(
        onHorizontalDragUpdate: (details) {
          if (details.delta.dx > 0 && details.globalPosition.dx < 30) {
            Navigator.of(context).pop();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              widget.item.title,
              style: theme.textTheme.headlineMedium,
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _confirmDelete(context),
              ),
            ],
            elevation: 0,
            backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.9),
          ),
          body: Stack(
            children: [
              // Background Symbol (Dove at bottom left)
              const Positioned.fill(
                child: SymbolBackground(
                  symbol: SymbolType.dove,
                  position: SymbolPosition.bottomLeft,
                  size: 250,
                  opacity: 0.05,
                  offset: -30,
                ),
              ),
              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Display the formatted timestamp
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        spacingL,
                        spacingL,
                        spacingL,
                        spacingS,
                      ),
                      child: Text(
                        formattedDate,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: primaryColor.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Display the content using MarkdownAdviceWidget
                    Padding(
                      padding: const EdgeInsets.all(spacingM),
                      child: GlassCard(
                        padding: const EdgeInsets.all(spacingL),
                        borderRadius: radiusXL,
                        child: MarkdownAdviceWidget(response: widget.item),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
