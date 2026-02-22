import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../services/providers.dart';
import '../state/app_state.dart';

class GrowScaffold extends ConsumerWidget {
  const GrowScaffold({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.floatingActionButton,
    this.withDrawer = true,
    this.showBackendChip = true,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool withDrawer;
  final bool showBackendChip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(growRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: <Widget>[
          if (showBackendChip)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Chip(
                visualDensity: VisualDensity.compact,
                label: Text(repository.isSupabaseEnabled ? 'Supabase' : 'Demo'),
              ),
            ),
          IconButton(
            tooltip: '다크모드 전환',
            onPressed: () =>
                ref.read(themeModeProvider.notifier).toggleLightDark(),
            icon: const Icon(Icons.dark_mode_outlined),
          ),
          ...?actions,
        ],
      ),
      drawer: withDrawer ? const _AppDrawer() : null,
      body: SafeArea(child: child),
      floatingActionButton: floatingActionButton,
    );
  }
}

class _DrawerItem {
  const _DrawerItem({
    required this.label,
    required this.icon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String route;
}

class _AppDrawer extends ConsumerWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFamilyId = ref.watch(selectedFamilyIdProvider);
    final currentChildId = ref.watch(selectedChildIdProvider);
    final childRoute = currentChildId == null
        ? '/children'
        : '/children/$currentChildId';

    const mainItems = <_DrawerItem>[
      _DrawerItem(label: '대시보드', icon: Icons.dashboard, route: '/dashboard'),
      _DrawerItem(label: '가족', icon: Icons.groups, route: '/family'),
      _DrawerItem(label: '아이 목록', icon: Icons.child_care, route: '/children'),
      _DrawerItem(label: '타임라인', icon: Icons.timeline, route: '/timeline'),
      _DrawerItem(label: '기록 허브', icon: Icons.fact_check, route: '/records'),
      _DrawerItem(label: '가족 피드', icon: Icons.photo_library, route: '/feed'),
      _DrawerItem(label: '자료실', icon: Icons.folder_shared, route: '/files'),
      _DrawerItem(label: '캘린더', icon: Icons.calendar_month, route: '/calendar'),
      _DrawerItem(label: '할 일', icon: Icons.checklist, route: '/tasks'),
      _DrawerItem(label: '통계', icon: Icons.insights, route: '/stats'),
      _DrawerItem(label: '채팅', icon: Icons.chat_bubble, route: '/chat'),
      _DrawerItem(
        label: '알림',
        icon: Icons.notifications,
        route: '/notifications',
      ),
      _DrawerItem(label: '검색', icon: Icons.search, route: '/search'),
      _DrawerItem(label: '응급 정보', icon: Icons.emergency, route: '/emergency'),
      _DrawerItem(label: '설정', icon: Icons.settings, route: '/settings'),
    ];

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(Icons.eco, size: 40, color: Colors.white),
                const SizedBox(height: 8),
                const Text(
                  'grow',
                  style: TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  currentFamilyId == null
                      ? '가족을 선택해주세요'
                      : '가족 ID: ${currentFamilyId.substring(0, 8)}...',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ...mainItems.map(
            (item) => ListTile(
              leading: Icon(item.icon),
              title: Text(item.label),
              onTap: () {
                Navigator.pop(context);
                context.go(item.route);
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('선택된 아이 상세'),
            onTap: () {
              Navigator.pop(context);
              context.go(childRoute);
            },
          ),
          ListTile(
            leading: const Icon(Icons.manage_accounts),
            title: const Text('프로필'),
            onTap: () {
              Navigator.pop(context);
              context.go('/profile');
            },
          ),
        ],
      ),
    );
  }
}
