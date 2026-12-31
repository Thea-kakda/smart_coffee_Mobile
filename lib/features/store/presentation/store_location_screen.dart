import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';
import '../application/selected_store_context.dart';
import '../domain/store_models.dart';
import '../domain/store_repository.dart';

class StoreLocationScreen extends StatefulWidget {
  const StoreLocationScreen({
    super.key,
    this.storeContext,
    this.storeRepository,
  });

  final SelectedStoreContext? storeContext;
  final StoreRepository? storeRepository;

  @override
  State<StoreLocationScreen> createState() => _StoreLocationScreenState();
}

class _StoreLocationScreenState extends State<StoreLocationScreen> {
  bool _loading = false;
  bool _hasError = false;
  List<StoreResponse> _stores = const [];

  bool get _isLive => widget.storeRepository != null;

  @override
  void initState() {
    super.initState();
    if (_isLive) {
      _loadStores();
    }
  }

  Future<void> _loadStores() async {
    final repo = widget.storeRepository;
    if (repo == null) return;
    setState(() {
      _loading = true;
      _hasError = false;
    });
    try {
      final page = await repo.listStores(size: 20);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _stores = page.items;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _hasError = true;
      });
    }
  }

  void _selectStore(StoreResponse store) {
    if (!store.active) return;
    widget.storeContext?.selectStore(store);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_isLive) {
      final selectedId = widget.storeContext?.selectedStoreId;
      return CustomerScaffoldScreen(
        title: l10n.storeLocationTitle,
        subtitle: l10n.storeLocationSubtitle,
        body:
            _loading
                ? const Center(child: CircularProgressIndicator())
                : _hasError
                ? Card(
                  child: Padding(
                    padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
                    child: Column(
                      children: [
                        Text(l10n.storeSelectionFailed),
                        const SizedBox(height: SmartCoffeeTokens.spacing8),
                        OutlinedButton(
                          onPressed: _loadStores,
                          child: Text(l10n.catalogRetry),
                        ),
                      ],
                    ),
                  ),
                )
                : _stores.isEmpty
                ? Center(child: Text(l10n.storeUnavailable))
                : ListView(
                  padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
                  children: [
                    for (final store in _stores)
                      Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          key: ValueKey('store-option-${store.storeId}'),
                          enabled: store.active,
                          leading: Icon(
                            selectedId == store.storeId
                                ? Icons.radio_button_checked
                                : Icons.storefront_outlined,
                            color:
                                store.active
                                    ? const Color(0xFF046D57)
                                    : SmartCoffeeTokens.textSecondary,
                          ),
                          title: Text(store.storeName),
                          subtitle: Text(
                            [
                              if (store.address != null &&
                                  store.address!.isNotEmpty)
                                store.address!,
                              if (store.phone != null &&
                                  store.phone!.isNotEmpty)
                                store.phone!,
                              !store.active
                                  ? l10n.storeUnavailable
                                  : store.open
                                  ? l10n.catalogAvailable
                                  : l10n.catalogUnavailable,
                            ].join(' • '),
                          ),
                          onTap:
                              store.active ? () => _selectStore(store) : null,
                        ),
                      ),
                  ],
                ),
      );
    }
    final stores = [
      (
        l10n.storePreviewToulKork,
        l10n.storeCityPhnomPenh,
        l10n.storeHoursMorningEvening,
      ),
      (l10n.storePreviewBkk1, l10n.storeCityPhnomPenh, l10n.storeHoursLate),
      (
        l10n.storePreviewSiemReap,
        l10n.storeCitySiemReap,
        l10n.storeHoursSiemReap,
      ),
    ];
    return CustomerScaffoldScreen(
      title: l10n.storeLocationTitle,
      subtitle: l10n.storeLocationSubtitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFFE7F2EE),
              borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
              border: Border.all(color: SmartCoffeeTokens.border),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.map_outlined,
                  size: 48,
                  color: Color(0xFF046D57),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.storeLocationTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final s in stores)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CustomerSectionCard(
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F8F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.storefront_outlined,
                        color: Color(0xFF046D57),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.$1,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.$2,
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(
                              color: SmartCoffeeTokens.textSecondary,
                            ),
                          ),
                          Text(
                            '${l10n.storeOpenLabel}: ${s.$3}',
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(
                              color: SmartCoffeeTokens.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          PreviewNotice(message: l10n.previewDataNotice),
        ],
      ),
    );
  }
}
