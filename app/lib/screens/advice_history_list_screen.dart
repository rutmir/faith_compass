import 'package:faith_compass/models/response.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/history_empty_state.dart' as ce;
import '../components/symbol_background.dart';
import '../constants/spacing.dart';
import '../localization/app_localizations.dart';
import '../screens/advice_view_screen.dart';
import '../services/advice_history_service.dart';
import '../services/connectivity_service.dart';
import '../widgets/advice_history_list_item.dart';

class AdviceHistoryListScreen extends StatefulWidget {
  const AdviceHistoryListScreen({super.key});

  @override
  State<AdviceHistoryListScreen> createState() =>
      _AdviceHistoryListScreenState();
}

class _AdviceHistoryListScreenState extends State<AdviceHistoryListScreen> {
  final AdviceHistoryService _adviceHistoryService = AdviceHistoryService();
  List<Response> _historyItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final items = await _adviceHistoryService.getHistoryItems();
      setState(() {
        _historyItems = items;
        _isLoading = false;
      });
    } catch (e) {
      // Handle error appropriately
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final connectivityService = Provider.of<ConnectivityService>(context);
    final theme = Theme.of(context);

    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        if (details.delta.dx > 0 && details.globalPosition.dx < 30) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            localizations.historyListTitle,
            style: theme.textTheme.headlineMedium,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          actions: [
            if (!connectivityService.isConnected)
              Padding(
                padding: const EdgeInsets.all(spacingM),
                child: Icon(Icons.wifi_off, color: theme.colorScheme.error),
              ),
          ],
          elevation: 0,
          backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.9),
        ),
        body: Stack(
          children: [
            // Background Symbol (Anchor at bottom right)
            Positioned.fill(
              child: SymbolBackground(
                symbol: SymbolType.crossCompass, // SymbolType.anchor,
                position: SymbolPosition.bottomRight,
                size: 450,
                opacity: 0.04,
                offset: 140,
                offset2: _historyItems.isEmpty ? 470 : 100,
              ),
            ),
            RefreshIndicator(
              onRefresh: _loadHistory,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _historyItems.isEmpty
                  ? ce.HistoryEmptyState(
                      title: localizations.historyEmptyTitle,
                      message: localizations.historyEmptyMessage,
                    )
                  : ListView.builder(
                      itemCount: _historyItems.length,
                      itemBuilder: (context, index) {
                        final item = _historyItems[index];
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: spacingS,
                              vertical: spacingXS,
                            ),
                            child: AdviceHistoryListItem(
                              item: item,
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        AdviceViewScreen(item: item),
                                  ),
                                );

                                // Handle the result from the detail screen
                                if (result != null && context.mounted) {
                                  if (result['deleted'] == true) {
                                    final localizations = AppLocalizations.of(
                                      context,
                                    )!;
                                    final deletedItem =
                                        result['item'] as Response;

                                    // Remove the deleted item from the list
                                    setState(() {
                                      _historyItems.removeWhere(
                                        (item) => item.id == deletedItem.id,
                                      );
                                    });

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          localizations.deleteSuccessMessage,
                                        ),
                                        duration: const Duration(seconds: 5),
                                        persist: false,
                                        action: SnackBarAction(
                                          label: localizations.undoButtonText,
                                          onPressed: () {
                                            // Re-insert the deleted item
                                            AdviceHistoryService().saveAdvice(
                                              deletedItem,
                                            );
                                            // Reload the history to show the restored item
                                            _loadHistory();
                                          },
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
