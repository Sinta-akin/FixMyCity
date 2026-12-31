// FixMyStreet — Map View with draggable bottom sheet
// ponytail: thin view, reactive to MapViewModel

import 'package:flutter/material.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:fixmycity/viewmodels/map_viewmodel.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/widgets/minimal_map_pin.dart';
import 'package:fixmycity/widgets/glass_bottom_sheet.dart';
import 'package:fixmycity/widgets/category_pill.dart';
import 'package:fixmycity/widgets/issue_card.dart';
import 'package:fixmycity/widgets/primary_button.dart';
import 'package:fixmycity/core/config.dart';
import 'package:fixmycity/views/issue_detail_view.dart';

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  late final MapViewModel _vm;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _vm = MapViewModel(AppDI.instance.issueRepository);
    _vm.addListener(() => setState(() {}));
    _vm.load();
  }

  @override
  void dispose() {
    _vm.removeListener(() => setState(() {}));
    _vm.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.fixTheme;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: theme.background,
      body: Stack(
        children: [
          // Map
          if (_vm.isLoading)
            const Center(child: CircularProgressIndicator())
          else
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _vm.center ?? const LatLng(27.7172, 85.3240),
                initialZoom: _vm.zoom,
                onPositionChanged: (position, _) {
                  _vm.setCenter(position.center);
                },
              ),
              children: [
                if (tileUrlTemplateOrNull != null)
                  TileLayer(
                    urlTemplate: tileUrlTemplateOrNull!,
                    userAgentPackageName: 'com.fixmystreet.fixmystreet',
                    additionalOptions: {'attribution': tileAttribution},
                  )
                else
                  // Prod misconfig: no tiles instead of hammering OSM.
                  ColoredBox(color: theme.mapPlaceholder),
                ..._vm.visibleIssues.map((issue) {
                  final pos = LatLng(
                    issue.location.latitude,
                    issue.location.longitude,
                  );
                  return MarkerLayer(
                    markers: [
                      Marker(
                        point: pos,
                        width: 44,
                        height: 44,
                        child: MinimalMapPin(
                          report: issue,
                          onTap: () => _showDetail(issue),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          // Filter chips overlay
          Positioned(
            top: 52,
            left: 16,
            right: 16,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  CategoryPill(
                    category: IssueCategory.roadFootpath,
                    isSelected:
                        _vm.categoryFilter == IssueCategory.roadFootpath,
                    onTap: () => _vm.setCategoryFilter(
                      _vm.categoryFilter == IssueCategory.roadFootpath
                          ? null
                          : IssueCategory.roadFootpath,
                    ),
                  ),
                  const SizedBox(width: 8),
                  CategoryPill(
                    category: IssueCategory.waste,
                    isSelected: _vm.categoryFilter == IssueCategory.waste,
                    onTap: () => _vm.setCategoryFilter(
                      _vm.categoryFilter == IssueCategory.waste
                          ? null
                          : IssueCategory.waste,
                    ),
                  ),
                  const SizedBox(width: 8),
                  CategoryPill(
                    category: IssueCategory.drainage,
                    isSelected: _vm.categoryFilter == IssueCategory.drainage,
                    onTap: () => _vm.setCategoryFilter(
                      _vm.categoryFilter == IssueCategory.drainage
                          ? null
                          : IssueCategory.drainage,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                tileAttribution,
                style: TextStyle(fontSize: 10, color: theme.labelSecondary),
              ),
            ),
          ),
          // Center-on-me button
          Positioned(
            bottom: 100,
            right: 16,
            child: FloatingActionButton.small(
              onPressed: () {
                _mapController.move(
                  _vm.center ?? const LatLng(27.7172, 85.3240),
                  16,
                );
              },
              backgroundColor: Colors.white,
              foregroundColor: theme.systemBlue,
              elevation: 0,
              child: const Icon(Icons.my_location, size: 18),
            ),
          ),
        ],
      ),
      bottomSheet: _vm.visibleIssues.isNotEmpty
          ? GlassBottomSheet(
              child: _BottomSheetContent(vm: _vm, l10n: l10n),
            )
          : null,
    );
  }

  void _showDetail(IssueReport report) {
    final l10n = AppLocalizations.of(context);
    GlassBottomSheet.show(
      context,
      builder: (_) => _DetailSheetContent(report: report, l10n: l10n),
    );
  }
}

class _BottomSheetContent extends StatelessWidget {
  const _BottomSheetContent({required this.vm, required this.l10n});
  final MapViewModel vm;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = context.fixTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: theme.fill,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                l10n.s('nearby_issues'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '${vm.visibleIssues.length} issues',
                style: TextStyle(
                  fontSize: 13,
                  color: theme.labelSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 300,
          child: ListView.builder(
            itemCount: vm.visibleIssues.length,
            itemBuilder: (_, i) => IssueCard(
              report: vm.visibleIssues[i],
              onTap: () => Navigator.pop(context),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _DetailSheetContent extends StatelessWidget {
  const _DetailSheetContent({required this.report, required this.l10n});
  final IssueReport report;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = context.fixTheme;
    final color = report.severityLevel.colorEn;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: theme.fill,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(
            report.category.assetName,
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      report.category.labelEn,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      report.severityLevel.labelEn,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                report.ticketId,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: theme.systemGray,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: theme.labelSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      report.displayAddress,
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.darkBackground,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  label: l10n.s('view_details'),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            IssueDetailView(ticketId: report.ticketId),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}
