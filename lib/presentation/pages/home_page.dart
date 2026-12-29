import 'dart:async';

import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/services/storage_service.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/logic/theme_viewmodel.dart';
import 'package:plant_care_app/presentation/pages/plant_details_page.dart';
import 'package:plant_care_app/presentation/pages/settings_page.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';
import 'package:plant_care_app/presentation/widgets/home/add_plant_fab.dart';
import 'package:plant_care_app/presentation/widgets/home/empty_state.dart';
import 'package:plant_care_app/presentation/widgets/home/home_header.dart';
import 'package:plant_care_app/presentation/widgets/home/home_shortcuts.dart';
import 'package:plant_care_app/presentation/widgets/home/plant_card.dart';
import 'package:plant_care_app/presentation/widgets/home/stats_row.dart';
import 'package:plant_care_app/presentation/widgets/home/urgent_banner.dart';
import 'package:plant_care_app/presentation/widgets/motion/list_motion.dart';
import 'package:plant_care_app/presentation/widgets/motion/reveal_route.dart';
import 'package:plant_care_app/presentation/widgets/onboarding/build_showcase.dart';
import 'package:provider/provider.dart';
import 'package:showcaseview/showcaseview.dart';

/// Which countdown the tiles show.
enum _Kind { water, feed, other }

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.storageService});
  final StorageService storageService;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _fabAnim;
  late final ShowcaseView _showcaseView;
  late ScrollController _scrollController;
  _Kind _kind = _Kind.water;
  _Kind _lastKind = _Kind.water;

  /// The tiles as they were last laid out. They keep this order while a tile
  /// shows its care being logged, and only then move to their new places.
  List<String> _order = <String>[];
  Set<String> _due = <String>{};
  bool _lead = false;
  Timer? _hold;
  final GlobalKey _tilesKey = GlobalKey();
  final Map<String, GlobalKey> _tileKeys = <String, GlobalKey>{};

  final GlobalKey _settingsKey = GlobalKey();
  final GlobalKey _statsKey = GlobalKey();
  final GlobalKey _sectionHeaderKey = GlobalKey();
  // The tour keys above do not sit on a widget of their own.
  final GlobalKey _listHeadingKey = GlobalKey();
  final GlobalKey _emptyStateKey = GlobalKey();
  final GlobalKey _fabKey = GlobalKey();
  final GlobalKey _urgentPlantKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _showcaseView = ShowcaseView.register(onFinish: () {});
    _scrollController = ScrollController();
    _fabAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startTourOrRequestPermission();
    });
  }

  @override
  void dispose() {
    _hold?.cancel();
    _showcaseView.unregister();
    _fabAnim.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startTourOrRequestPermission() {
    if (!mounted) return;

    if (!widget.storageService.hasSeenHomeTour()) {
      _startShowcaseTour();
      widget.storageService.setSeenHomeTour();
    }
  }

  void _startShowcaseTour() {
    if (!mounted) return;
    final PlantViewModel plantVm = context.read<PlantViewModel>();
    _showcaseView.startShowCase([
      _settingsKey,
      _statsKey,
      _sectionHeaderKey,
      if (plantVm.plants.isEmpty) _emptyStateKey else _urgentPlantKey,
      _fabKey,
    ]);
  }

  /// Shows the tab that has work waiting and scrolls its tiles into view.
  void _scrollToUrgentPlants(List<PlantModel> plants) {
    if (!mounted) return;
    _show(
      plants.any((PlantModel p) => p.needsWaterNow) ? _Kind.water : _Kind.feed,
    );
    final BuildContext? heading = _listHeadingKey.currentContext;
    if (heading != null) {
      Scrollable.ensureVisible(
        heading,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    }
  }

  void _show(_Kind kind) {
    _hold?.cancel();
    _hold = null;
    _due = <String>{};
    setState(() {
      _lastKind = _kind;
      _kind = kind;
    });
  }

  /// The job a plant's tile counts down to on the current tab.
  CareItem? _item(PlantModel p) => switch (_kind) {
    _Kind.water => p.waterItem,
    _Kind.feed => p.feedItem,
    // The extra task that is due soonest, if the plant has any.
    _Kind.other =>
      (p.careItems.skip(2).toList()
            ..sort((CareItem a, CareItem b) => a.due.compareTo(b.due)))
          .firstOrNull,
  };

  List<Widget> _tiles(List<PlantModel> plants) {
    final DateTime now = DateTime.now();
    // Soonest first; plants with nothing to count go last.
    final List<({PlantModel plant, CareItem? item})> entries =
        <({PlantModel plant, CareItem? item})>[
          for (final PlantModel p in plants) (plant: p, item: _item(p)),
        ]..sort((a, b) {
          if (a.item == null || b.item == null) {
            return (a.item == null ? 1 : 0) - (b.item == null ? 1 : 0);
          }
          return a.item!.due.compareTo(b.item!.due);
        });

    final Set<String> due = <String>{
      for (final e in entries)
        if (e.item?.isDueOn(now) ?? false) e.plant.id,
    };
    final Set<String> ids = <String>{for (final e in entries) e.plant.id};
    if (!MediaQuery.disableAnimationsOf(context) &&
        _due.intersection(ids).difference(due).isNotEmpty) {
      _hold?.cancel();
      _hold = Timer(careSceneTime, () => setState(() => _hold = null));
    }
    if (_hold != null &&
        _order.length == ids.length &&
        ids.containsAll(_order)) {
      entries.sort(
        (a, b) =>
            _order.indexOf(a.plant.id).compareTo(_order.indexOf(b.plant.id)),
      );
    } else {
      _order = <String>[for (final e in entries) e.plant.id];
      _lead = due.contains(_order.first);
    }
    _due = due;
    _tileKeys.removeWhere((String id, _) => !ids.contains(id));

    Widget card(int i, {bool wide = false}) {
      final PlantModel plant = entries[i].plant;
      final CareItem? item = entries[i].item;
      return Glide(
        key: _tileKeys.putIfAbsent(plant.id, GlobalKey.new),
        area: _tilesKey,
        child: SpringIn(
          index: i,
          child: Builder(
            builder: (BuildContext tile) => PlantCard(
              plant: plant,
              item: item,
              wide: wide,
              onTap: () => Navigator.push(
                context,
                revealRoute<void>(
                  tile,
                  page: (_) => PlantDetailsPage(plantId: plant.id),
                  color: item == null
                      ? AppColors.fieldTone(Theme.of(context).brightness).bg
                      : item.isDueOn(now)
                      ? careTone(item.type).bg
                      : AppColors.okTone(Theme.of(context).brightness).bg,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final bool lead = _lead;
    return <Widget>[
      if (lead) card(0, wide: true),
      for (int i = lead ? 1 : 0; i < entries.length; i += 2)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(child: card(i)),
                const SizedBox(width: 10),
                Expanded(
                  child: i + 1 < entries.length
                      ? card(i + 1)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final PlantViewModel plantVm = context.watch<PlantViewModel>();
    final bool isDark = context.watch<ThemeViewModel>().isDarkMode;
    final loc = AppLocalizations.of(context)!;
    final List<PlantModel> plants = plantVm.plants;
    final int urgent = plants
        .where((PlantModel p) => p.needsWaterNow || p.needsFoodNow)
        .length;

    return Scaffold(
      appBar: HomeAppBar(
        isDark: isDark,
        showcaseKey: _settingsKey,
        showcaseTitle: loc.tourSettingsTitle,
        showcaseDesc: loc.tourSettingsDesc,
        onSettingsTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
        ),
      ),
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: buildShowcase(
                  key: _statsKey,
                  title: loc.tourStatsTitle,
                  description: loc.tourStatsDesc,
                  isDark: isDark,
                  targetBorderRadius: BorderRadius.circular(18),
                  child: StatsRow(plantVm: plantVm),
                ),
              ),
            ),
            if (plants.isNotEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: HomeShortcuts(),
                ),
              ),
            if (urgent > 0)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: UrgentBanner(
                    urgentCount: urgent,
                    onTap: () => _scrollToUrgentPlants(plants),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: buildShowcase(
                key: _sectionHeaderKey,
                title: loc.tourSectionTitle,
                description: loc.tourSectionDesc,
                isDark: isDark,
                child: Padding(
                  key: _listHeadingKey,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                  child: plants.isEmpty
                      ? Text(
                          loc.myPlants,
                          style: Theme.of(context).textTheme.headlineMedium,
                        )
                      : _KindTabs(
                          kind: _kind,
                          last: _lastKind,
                          onChanged: _show,
                        ),
                ),
              ),
            ),
            if (plants.isEmpty)
              SliverToBoxAdapter(
                child: buildShowcase(
                  key: _emptyStateKey,
                  title: loc.tourEmptyTitle,
                  description: loc.tourEmptyDesc,
                  isDark: isDark,
                  child: const EmptyPlantState(),
                ),
              )
            else
              SliverPadding(
                // The bottom keeps the last tile clear of the add button.
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                sliver: SliverToBoxAdapter(
                  key: _urgentPlantKey,
                  // One box, so that tiles can slide from row to row.
                  // shortcut: builds every tile at once, go back to a lazy
                  // list if people keep hundreds of plants.
                  child: Column(
                    key: _tilesKey,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _tiles(plants),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: buildShowcase(
        key: _fabKey,
        title: loc.tourFabTitle,
        description: loc.tourFabDesc,
        isDark: isDark,
        targetBorderRadius: BorderRadius.circular(20),
        child: AddPlantFAB(animation: _fabAnim),
      ),
    );
  }
}

/// Watering, Feeding and Other as large words; the chosen one is underlined.
class _KindTabs extends StatelessWidget {
  const _KindTabs({
    required this.kind,
    required this.last,
    required this.onChanged,
  });
  final _Kind kind;

  /// The tab that was chosen before, which the underline slides from.
  final _Kind last;
  final ValueChanged<_Kind> onChanged;

  /// The side of [tab]'s underline that faces the other tab in the move.
  AlignmentDirectional _towards(_Kind tab) =>
      (tab == kind ? last : kind).index > tab.index
      ? AlignmentDirectional.bottomEnd
      : AlignmentDirectional.bottomStart;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final Map<_Kind, String> labels = <_Kind, String>{
      _Kind.water: loc.scheduleWatering,
      _Kind.feed: loc.scheduleFeeding,
      _Kind.other: loc.tabOther,
    };
    return Wrap(
      spacing: 18,
      children: <Widget>[
        for (final MapEntry<_Kind, String> e in labels.entries)
          Semantics(
            button: true,
            selected: e.key == kind,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => onChanged(e.key),
              child: Stack(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 12),
                    child: Text(
                      e.value,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: e.key == kind
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  // Leaves towards the new tab and arrives from the old one,
                  // so it reads as one line that slides.
                  Positioned.fill(
                    child: Align(
                      alignment: AlignmentDirectional.bottomStart,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: e.key == kind ? 1 : 0),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 320),
                        curve: Curves.easeInOutCubic,
                        builder: (_, double t, _) => Align(
                          alignment: _towards(e.key),
                          child: FractionallySizedBox(
                            widthFactor: t,
                            child: Container(
                              height: 4,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
