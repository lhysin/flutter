import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/record_modules.dart';
import '../screens/app_screens.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final routes = <RouteBase>[
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(path: '/signin', builder: (context, state) => const SignInScreen()),
    GoRoute(path: '/signup', builder: (context, state) => const SignUpScreen()),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/family',
      builder: (context, state) => const FamilyHubScreen(),
    ),
    GoRoute(
      path: '/family/members',
      builder: (context, state) => const ManageMembersScreen(),
    ),
    GoRoute(
      path: '/family/invite',
      builder: (context, state) => const InviteMemberScreen(),
    ),
    GoRoute(
      path: '/children',
      builder: (context, state) => const ChildrenScreen(),
    ),
    GoRoute(
      path: '/children/new',
      builder: (context, state) => const AddChildScreen(),
    ),
    GoRoute(
      path: '/children/:id',
      builder: (context, state) =>
          ChildDetailScreen(childId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/children/:id/growth',
      builder: (context, state) =>
          ChildGrowthScreen(childId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/timeline',
      builder: (context, state) => const TimelineScreen(),
    ),
    GoRoute(
      path: '/records',
      builder: (context, state) => const RecordsHubScreen(),
    ),
    GoRoute(
      path: '/records/export',
      builder: (context, state) => const RecordsExportScreen(),
    ),
    GoRoute(
      path: '/records/filter',
      builder: (context, state) => const RecordsFilterScreen(),
    ),
    ..._recordRoutes(),
    GoRoute(path: '/feed', builder: (context, state) => const FeedScreen()),
    GoRoute(
      path: '/feed/compose',
      builder: (context, state) => const ComposePostScreen(),
    ),
    GoRoute(
      path: '/files',
      builder: (context, state) => const FileVaultScreen(),
    ),
    GoRoute(
      path: '/calendar',
      builder: (context, state) => const CalendarScreen(),
    ),
    GoRoute(
      path: '/calendar/new',
      builder: (context, state) => const AddEventScreen(),
    ),
    GoRoute(path: '/tasks', builder: (context, state) => const TasksScreen()),
    GoRoute(
      path: '/tasks/new',
      builder: (context, state) => const AddTaskScreen(),
    ),
    GoRoute(
      path: '/stats',
      builder: (context, state) => const StatsOverviewScreen(),
    ),
    GoRoute(
      path: '/stats/weekly',
      builder: (context, state) => const WeeklyReportScreen(),
    ),
    GoRoute(
      path: '/stats/monthly',
      builder: (context, state) => const MonthlyReportScreen(),
    ),
    GoRoute(
      path: '/stats/compare',
      builder: (context, state) => const CompareChildrenScreen(),
    ),
    GoRoute(
      path: '/stats/trend',
      builder: (context, state) => const StatsTrendScreen(),
    ),
    GoRoute(
      path: '/stats/insights',
      builder: (context, state) => const StatsInsightsScreen(),
    ),
    GoRoute(
      path: '/stats/export',
      builder: (context, state) => const StatsExportScreen(),
    ),
    GoRoute(path: '/chat', builder: (context, state) => const ChatScreen()),
    GoRoute(
      path: '/chat/:channelId',
      builder: (context, state) => ChatRoomScreen(
        channelId: state.pathParameters['channelId']!,
        channelName: state.uri.queryParameters['name'] ?? '채팅방',
      ),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/notifications/rules',
      builder: (context, state) => const NotificationRulesScreen(),
    ),
    GoRoute(
      path: '/notifications/digest',
      builder: (context, state) => const NotificationDigestScreen(),
    ),
    GoRoute(path: '/search', builder: (context, state) => const SearchScreen()),
    GoRoute(
      path: '/emergency',
      builder: (context, state) => const EmergencyScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/settings/theme',
      builder: (context, state) => const ThemeSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/backup',
      builder: (context, state) => const BackupCenterScreen(),
    ),
    GoRoute(
      path: '/settings/sync',
      builder: (context, state) => const SyncStatusScreen(),
    ),
    GoRoute(
      path: '/settings/security',
      builder: (context, state) => const SecurityCenterScreen(),
    ),
    GoRoute(
      path: '/settings/performance',
      builder: (context, state) => const PerformanceScreen(),
    ),
    GoRoute(
      path: '/settings/qa',
      builder: (context, state) => const QaDashboardScreen(),
    ),
    GoRoute(
      path: '/settings/ops-report',
      builder: (context, state) => const OperationsReportScreen(),
    ),
    GoRoute(
      path: '/settings/ops-archive',
      builder: (context, state) => const OpsArchiveScreen(),
    ),
    GoRoute(
      path: '/settings/release',
      builder: (context, state) => const ReleaseReadinessScreen(),
    ),
  ];

  return GoRouter(
    initialLocation: '/',
    routes: routes,
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('오류')),
      body: Center(child: Text('페이지를 찾을 수 없습니다.\n${state.uri.toString()}')),
    ),
  );
});

List<RouteBase> _recordRoutes() {
  final routes = <RouteBase>[];
  for (final module in recordModules) {
    routes.add(
      GoRoute(
        path: '/records/${module.id}',
        builder: (context, state) => RecordListScreen(moduleId: module.id),
      ),
    );
    routes.add(
      GoRoute(
        path: '/records/${module.id}/new',
        builder: (context, state) => RecordFormScreen(moduleId: module.id),
      ),
    );
    routes.add(
      GoRoute(
        path: '/records/${module.id}/stats',
        builder: (context, state) => RecordStatsScreen(moduleId: module.id),
      ),
    );
  }
  return routes;
}
