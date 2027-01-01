import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/service_category_item.dart';
import '../models/service_popular_item.dart';

/// Minimal Material Design 3 quick-search bottom sheet for filtering and
/// launching home services directly from the Services Home search bar.
class ServicesQuickSearchSheet extends StatefulWidget {
  final List<ServiceCategoryItem> categories;
  final List<ServicePopularItem> popularServices;
  final ValueChanged<String> onCategoryTap;
  final ValueChanged<ServicePopularItem> onPopularTap;

  const ServicesQuickSearchSheet({
    super.key,
    required this.categories,
    required this.popularServices,
    required this.onCategoryTap,
    required this.onPopularTap,
  });

  static Future<void> show(
    BuildContext context, {
    required List<ServiceCategoryItem> categories,
    required List<ServicePopularItem> popularServices,
    required ValueChanged<String> onCategoryTap,
    required ValueChanged<ServicePopularItem> onPopularTap,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ServicesQuickSearchSheet(
        categories: categories,
        popularServices: popularServices,
        onCategoryTap: onCategoryTap,
        onPopularTap: onPopularTap,
      ),
    );
  }

  @override
  State<ServicesQuickSearchSheet> createState() => _ServicesQuickSearchSheetState();
}

class _ServicesQuickSearchSheetState extends State<ServicesQuickSearchSheet> {
  final TextEditingController _queryController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final normalized = _query.trim().toLowerCase();

    final matchingCategories = widget.categories.where((item) {
      if (normalized.isEmpty) return true;
      return item.title.replaceAll('\n', ' ').toLowerCase().contains(normalized);
    }).toList();

    final matchingPopular = widget.popularServices.where((item) {
      if (normalized.isEmpty) return true;
      return item.title.replaceAll('\n', ' ').toLowerCase().contains(normalized);
    }).toList();

    return Container(
      margin: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 48),
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 12),
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Search Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _queryController,
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search cleaning, AC service, repair...',
                  prefixIcon: Icon(Icons.search_rounded, color: colorScheme.primary),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () {
                            _queryController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: colorScheme.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colorScheme.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colorScheme.outlineVariant),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Results List
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                children: [
                  if (matchingCategories.isNotEmpty) ...[
                    Text(
                      'Services',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...matchingCategories.map((cat) {
                      final label = cat.title.replaceAll('\n', ' ');
                      return ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            cat.isInstant
                                ? Icons.bolt_rounded
                                : Icons.home_repair_service_rounded,
                            color: colorScheme.primary,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          label,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        trailing: Icon(
                          Icons.north_west_rounded,
                          size: 16,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          widget.onCategoryTap(label);
                        },
                      );
                    }),
                  ],
                  if (matchingPopular.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Most Booked',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...matchingPopular.map((item) {
                      final label = item.title.replaceAll('\n', ' ');
                      return ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                              width: 0.8,
                            ),
                          ),
                          child: Icon(
                            Icons.trending_up_rounded,
                            color: colorScheme.primary,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          label,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        subtitle: Text(
                          '${item.rating.toStringAsFixed(1)} rating',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: colorScheme.primary,
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          widget.onPopularTap(item);
                        },
                      );
                    }),
                  ],
                  if (matchingCategories.isEmpty && matchingPopular.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Center(
                        child: Text(
                          'No matching services found for "$_query"',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
