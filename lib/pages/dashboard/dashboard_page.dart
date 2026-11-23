import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:provider/provider.dart';

import '../../components/common/brand_backdrop.dart';
import '../../components/common/brand_hero.dart';
import '../../components/common/brand_panel.dart';
import '../../components/common/brand_top_bar.dart';
import '../../components/common/theme_toggle.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/user/user.dart';
import '../../router/app_routes.dart';
import '../../store/activity_log/activity_logs_store.dart';
import '../../store/auth/auth_store.dart';
import '../../store/master_data/master_data_store.dart';
import '../../store/reports/report_export_store.dart';
import '../../store/sessions/dashboard_metrics_store.dart';
import '../../store/sessions/dashboard_sessions_store.dart';
import '../../store/sessions/session_detail_store.dart';
import '../../store/sessions/session_evaluation_store.dart';
import '../../store/sessions/session_results_store.dart';
import '../../store/users/user_import_store.dart';
import '../../store/users/users_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/localized_labels.dart';
import '../master_data/master_data_page.dart';
import 'admin_dashboard.dart';
import 'inspector_dashboard.dart';
import 'manager_dashboard.dart';
import 'role_sidebar.dart';
import 'sessions_tab.dart';

/// Tabs hosted by the dashboard shell.
///
/// Core navigation lives in the bottom [GNav]. Master data is available to
/// Admin and Manager; Manager sees it read-only. Inspector keeps only the
/// dashboard and session tabs.
enum _DashboardTab { dashboard, sessions, masterData }

/// Landing screen for authenticated users.
///
/// It shares the login header (brand top bar, hero and raised panel) and hosts
/// the role tabs. The top bar opens a role-aware drawer for secondary menus.
/// Every value is rendered from backend responses; no metric or authorization
/// rule is computed here.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final PageController _pageController = PageController();
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    // Refresh the stored profile once so a role/status change made by an admin
    // is reflected without waiting for the next login. Never block the first
    // frame on this network call.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(context.read<AuthStore>().refreshCurrentUser());
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authStore = context.watch<AuthStore>();
    final user = authStore.user;
    final tabs = _tabsFor(user);
    final index = _tabIndex >= tabs.length ? 0 : _tabIndex;
    final tab = tabs[index];

    return Scaffold(
      key: _scaffoldKey,
      drawer: RoleSidebar(
        user: user,
        selectedSection: tab == _DashboardTab.masterData
            ? context.watch<MasterDataStore>().section
            : null,
        onSelectMasterData:
            user?.role == UserRole.admin || user?.role == UserRole.manager
            ? _selectMasterData
            : null,
        onOpenUsers: user?.role == UserRole.admin
            ? () => Navigator.of(context).pushNamed(AppRoutes.users)
            : null,
        onOpenActivityLogs: user?.role == UserRole.admin
            ? () => Navigator.of(context).pushNamed(AppRoutes.activityLogs)
            : null,
        onCreateSession: user?.role == UserRole.admin
            ? _openCreateSession
            : null,
        onOpenSettings: () =>
            Navigator.of(context).pushNamed(AppRoutes.settings),
        onRefresh: _refresh,
        onLogout: authStore.isSubmitting ? null : _logout,
      ),
      body: BrandBackdrop(
        child: SafeArea(
          bottom: false,
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 24, 0),
                      child: BrandTopBar(
                        showBrandIdentity: false,
                        showLanguageSelector: false,
                        leading: IconButton(
                          tooltip: l10n.dashboardOpenMenu,
                          onPressed: () =>
                              _scaffoldKey.currentState?.openDrawer(),
                          icon: const Icon(
                            Icons.menu_rounded,
                            color: Colors.white,
                          ),
                        ),
                        trailing: const <Widget>[
                          ThemeToggle(isDarkBackground: true),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                      child: BrandHero(
                        eyebrow: _eyebrow(l10n, tab),
                        title: _title(l10n, user, tab),
                        subtitle: _subtitle(l10n, tab),
                        child: tab == _DashboardTab.dashboard
                            ? _IdentityChips(user: user)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            body: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (value) => setState(() => _tabIndex = value),
              children: [
                for (final item in tabs)
                  BrandPanel(child: _buildTabContent(item, user)),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _DashboardNavBar(
        tabs: tabs,
        selectedIndex: index,
        onTabChange: _selectTab,
      ),
    );
  }

  Widget _buildTabContent(_DashboardTab tab, User? user) {
    return switch (tab) {
      _DashboardTab.dashboard => _DashboardTabView(user: user),
      _DashboardTab.sessions => SessionsTab(
        user: user,
        sessionsStore: context.read<DashboardSessionsStore>(),
      ),
      _DashboardTab.masterData => MasterDataPage(
        readOnly: user?.role != UserRole.admin,
      ),
    };
  }

  List<_DashboardTab> _tabsFor(User? user) {
    if (user?.role == UserRole.admin || user?.role == UserRole.manager) {
      return const [
        _DashboardTab.dashboard,
        _DashboardTab.sessions,
        _DashboardTab.masterData,
      ];
    }
    return const [_DashboardTab.dashboard, _DashboardTab.sessions];
  }

  _DashboardTab _currentTab(User? user) {
    final tabs = _tabsFor(user);
    return tabs[_tabIndex >= tabs.length ? 0 : _tabIndex];
  }

  void _selectTab(int index) {
    final tabs = _tabsFor(context.read<AuthStore>().user);
    if (index < 0 || index >= tabs.length || index == _tabIndex) {
      return;
    }
    setState(() => _tabIndex = index);
    _pageController.jumpToPage(index);
  }

  void _selectMasterData(MasterDataSection section) {
    final tabs = _tabsFor(context.read<AuthStore>().user);
    final index = tabs.indexOf(_DashboardTab.masterData);
    if (index < 0) {
      return;
    }
    _selectTab(index);
    unawaited(context.read<MasterDataStore>().selectSection(section));
  }

  /// Opens the create flow from the sidebar, then the new session detail.
  ///
  /// The sessions tab is selected first so the refreshed list is visible when
  /// the detail page is closed.
  Future<void> _openCreateSession() async {
    final tabs = _tabsFor(context.read<AuthStore>().user);
    final index = tabs.indexOf(_DashboardTab.sessions);
    if (index >= 0) {
      _selectTab(index);
    }

    // The router builds untyped MaterialPageRoutes, so push without a type
    // argument and cast the popped value instead. pushNamed<String> makes the
    // Navigator cast the route itself and fails at runtime.
    final createdId = await Navigator.of(
      context,
    ).pushNamed(AppRoutes.sessionCreate) as String?;
    if (!mounted) {
      return;
    }
    if (createdId != null) {
      await Navigator.of(context).pushNamed(AppRoutes.sessionDetail(createdId));
    }
    if (!mounted) {
      return;
    }
    await context.read<DashboardSessionsStore>().refresh();
  }

  Future<void> _refresh() {
    final tab = _currentTab(context.read<AuthStore>().user);
    if (tab == _DashboardTab.masterData) {
      return context.read<MasterDataStore>().refresh();
    }
    return context.read<DashboardSessionsStore>().refresh();
  }

  Future<void> _logout() async {
    // Every user-scoped store is cleared before the token is discarded so no
    // data from the previous account survives the next login.
    context.read<MasterDataStore>().clear();
    context.read<UsersStore>().clear();
    context.read<UserImportStore>().clear();
    context.read<ReportExportStore>().clear();
    context.read<ActivityLogsStore>().clear();
    context.read<DashboardSessionsStore>().clear();
    context.read<DashboardMetricsStore>().clear();
    context.read<SessionDetailStore>().clear();
    context.read<SessionEvaluationStore>().clear();
    context.read<SessionResultsStore>().clear();
    await context.read<AuthStore>().logout();
  }

  String _eyebrow(AppLocalizations l10n, _DashboardTab tab) {
    return switch (tab) {
      _DashboardTab.dashboard => l10n.dashboardEyebrow,
      _DashboardTab.sessions => l10n.sessionsTabEyebrow,
      _DashboardTab.masterData => l10n.masterDataEyebrow,
    };
  }

  String _title(AppLocalizations l10n, User? user, _DashboardTab tab) {
    return switch (tab) {
      _DashboardTab.dashboard => l10n.dashboardGreeting(
        user?.name ?? l10n.unknownUser,
      ),
      _DashboardTab.sessions => l10n.sessionsTabTitle,
      _DashboardTab.masterData => l10n.masterDataTitle,
    };
  }

  String _subtitle(AppLocalizations l10n, _DashboardTab tab) {
    return switch (tab) {
      _DashboardTab.dashboard => l10n.dashboardHeroSubtitle,
      _DashboardTab.sessions => l10n.sessionsTabSubtitle,
      _DashboardTab.masterData => l10n.masterDataSubtitle,
    };
  }
}

/// Scrollable wrapper of the role dashboard inside the raised panel.
class _DashboardTabView extends StatelessWidget {
  const _DashboardTabView({required this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    final sessionsStore = context.read<DashboardSessionsStore>();

    return RefreshIndicator(
      onRefresh: sessionsStore.refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: _buildRoleContent(context),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleContent(BuildContext context) {
    final sessionsStore = context.read<DashboardSessionsStore>();

    return switch (user?.role) {
      UserRole.inspector => InspectorDashboard(
        user: user,
        sessionsStore: sessionsStore,
      ),
      UserRole.manager => ManagerDashboard(
        user: user,
        sessionsStore: sessionsStore,
        metricsStore: context.read<DashboardMetricsStore>(),
      ),
      UserRole.admin => AdminDashboard(
        user: user,
        sessionsStore: sessionsStore,
      ),
      _ => const _PlaceholderCard(),
    };
  }
}

/// Role, employee code and account status shown under the hero title.
class _IdentityChips extends StatelessWidget {
  const _IdentityChips({required this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = user?.status;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _IdentityChip(
          icon: Icons.person_outline,
          label: localizeRole(l10n, user?.role),
        ),
        _IdentityChip(
          icon: Icons.badge_outlined,
          label: user?.employeeCode ?? l10n.unknownValue,
        ),
        if (status != null)
          _IdentityChip(
            icon: Icons.verified_outlined,
            label: localizeAccountStatus(l10n, status),
          ),
      ],
    );
  }
}

class _IdentityChip extends StatelessWidget {
  const _IdentityChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFFB2E2DF)),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardNavBar extends StatelessWidget {
  const _DashboardNavBar({
    required this.tabs,
    required this.selectedIndex,
    required this.onTabChange,
  });

  final List<_DashboardTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabChange;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          // `GNav.padding` is applied inside each tab, not around the row, so
          // the outer gutter has to come from this wrapper. Without it the
          // selected pill sits flush against the screen edge.
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: GNav(
            selectedIndex: selectedIndex,
            onTabChange: onTabChange,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.lg,
            ),
            tabMargin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            gap: AppSpacing.sm,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            backgroundColor: palette.surfaceRaised,
            color: palette.textSecondary,
            activeColor: palette.accent,
            tabBackgroundColor: palette.accent.withValues(alpha: 0.12),
            tabBorderRadius: AppRadius.md,
            iconSize: 22,
            textStyle: AppTextStyles.label.copyWith(fontSize: 12),
            tabs: [
              for (var index = 0; index < tabs.length; index++)
                GButton(
                  icon: _icon(tabs[index]),
                  text: _label(l10n, tabs[index]),
                  textColor: selectedIndex == index
                      ? palette.accent
                      : palette.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _icon(_DashboardTab tab) {
    return switch (tab) {
      _DashboardTab.dashboard => Icons.space_dashboard_outlined,
      _DashboardTab.sessions => Icons.event_note_outlined,
      _DashboardTab.masterData => Icons.dataset_outlined,
    };
  }

  String _label(AppLocalizations l10n, _DashboardTab tab) {
    return switch (tab) {
      _DashboardTab.dashboard => l10n.navDashboard,
      _DashboardTab.sessions => l10n.navSessions,
      _DashboardTab.masterData => l10n.navMasterData,
    };
  }
}

class _PlaceholderCard extends StatelessWidget {
  const _PlaceholderCard();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.dashboardSummaryTitle,
              style: AppTextStyles.sectionTitle.copyWith(
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.dashboardSummaryBody,
              style: AppTextStyles.body.copyWith(color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
