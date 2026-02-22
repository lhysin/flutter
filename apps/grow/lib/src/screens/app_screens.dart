import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../config/record_modules.dart';
import '../models/app_models.dart';
import '../services/providers.dart';
import '../state/app_state.dart';
import '../widgets/grow_scaffold.dart';

final _dateFormat = DateFormat('yyyy.MM.dd HH:mm');
final _dayFormat = DateFormat('MM/dd');

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) {
        return;
      }
      context.go('/onboarding');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              Color(0xFF0B3C5D),
              Color(0xFF3282B8),
              Color(0xFF8FD3FE),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(Icons.eco, size: 96, color: Colors.white),
              SizedBox(height: 16),
              Text(
                'grow',
                style: TextStyle(
                  fontSize: 44,
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '공동 육아를 위한 통합 기록 앱',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  static const _pages = <({IconData icon, String title, String desc})>[
    (
      icon: Icons.family_restroom,
      title: '여러 가족 구성원이 함께',
      desc: '부모, 조부모, 보호자가 한 공간에서 기록과 일정을 공유합니다.',
    ),
    (
      icon: Icons.multiple_stop,
      title: '다자녀 관리 최적화',
      desc: '아이별 성장/건강/생활 패턴을 분리 기록하고 비교 통계를 확인합니다.',
    ),
    (
      icon: Icons.analytics,
      title: '실시간 통계와 공유',
      desc: '기록은 자동 집계되어 리포트로 제공되고 사진/자료실도 함께 관리됩니다.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (value) => setState(() => _index = value),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(page.icon, size: 96),
                        const SizedBox(height: 20),
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          page.desc,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(
                _pages.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _index == index ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: _index == index
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  TextButton(
                    onPressed: () => context.go('/signin'),
                    child: const Text('건너뛰기'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      if (isLast) {
                        context.go('/signin');
                        return;
                      }
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      );
                    },
                    child: Text(isLast ? '시작하기' : '다음'),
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

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _submitting = true);
    final repo = ref.read(growRepositoryProvider);
    try {
      await repo.signIn(_emailController.text.trim(), _passwordController.text);
      if (!mounted) {
        return;
      }
      context.go('/dashboard');
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('로그인 실패: $error')));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GrowScaffold(
      title: '로그인',
      withDrawer: false,
      showBackendChip: false,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'grow에 오신 것을 환영합니다',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: '이메일',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      if (value == null || !value.contains('@')) {
                        return '유효한 이메일을 입력하세요.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: '비밀번호',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.length < 6) {
                        return '비밀번호는 6자 이상이어야 합니다.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _submitting ? null : _submit,
                    icon: _submitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.login),
                    label: const Text('로그인'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.go('/forgot-password'),
                    child: const Text('비밀번호를 잊으셨나요?'),
                  ),
                  TextButton(
                    onPressed: () => context.go('/signup'),
                    child: const Text('회원가입'),
                  ),
                  const SizedBox(height: 8),
                  const _InfoBanner(
                    message:
                        'Supabase 설정이 없어도 Demo 모드로 기능을 체험할 수 있습니다.\n실사용 시 --dart-define으로 URL/ANON KEY를 전달하세요.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _submitting = true);
    final repo = ref.read(growRepositoryProvider);

    try {
      await repo.signUp(
        _emailController.text.trim(),
        _passwordController.text,
        _nameController.text.trim(),
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('회원가입 완료')));
      context.go('/signin');
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('회원가입 실패: $error')));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GrowScaffold(
      title: '회원가입',
      withDrawer: false,
      showBackendChip: false,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: '이름',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? '이름을 입력하세요.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: '이메일',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) =>
                        (value == null || !value.contains('@'))
                        ? '유효한 이메일을 입력하세요.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: '비밀번호',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (value) => (value == null || value.length < 6)
                        ? '6자 이상 입력하세요.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _submitting ? null : _submit,
                    child: Text(_submitting ? '처리 중...' : '계정 만들기'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    final email = _emailController.text.trim();
    if (!email.contains('@')) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('이메일 형식이 올바르지 않습니다.')));
      return;
    }
    setState(() => _sending = true);

    try {
      await ref.read(growRepositoryProvider).resetPassword(email);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('비밀번호 재설정 메일을 전송했습니다.')));
      context.go('/signin');
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('전송 실패: $error')));
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GrowScaffold(
      title: '비밀번호 재설정',
      withDrawer: false,
      showBackendChip: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text('가입한 이메일 주소를 입력하세요.'),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: '이메일',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _sending ? null : _reset,
                  child: Text(_sending ? '전송 중...' : '재설정 메일 보내기'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '대시보드',
      child: FutureBuilder<List<Family>>(
        future: repo.fetchFamilies(),
        builder: (context, familySnapshot) {
          if (familySnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final families = familySnapshot.data ?? <Family>[];
          if (families.isEmpty) {
            return _EmptyState(
              icon: Icons.group_add,
              title: '가족을 먼저 생성하세요',
              message: '기록/공유/통계를 사용하려면 가족 워크스페이스가 필요합니다.',
              actionLabel: '가족 만들기',
              onAction: () => context.go('/family'),
            );
          }

          final selectedFamilyId = ref.watch(selectedFamilyIdProvider);
          final familyId = selectedFamilyId ?? families.first.id;
          if (selectedFamilyId == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(selectedFamilyIdProvider.notifier).state = familyId;
            });
          }

          return FutureBuilder<List<ChildProfile>>(
            future: repo.fetchChildren(familyId),
            builder: (context, childSnapshot) {
              final children = childSnapshot.data ?? <ChildProfile>[];
              final selectedChildId = ref.watch(selectedChildIdProvider);
              if (children.isNotEmpty && selectedChildId == null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  ref.read(selectedChildIdProvider.notifier).state =
                      children.first.id;
                });
              }

              return ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  _FamilySelector(
                    families: families,
                    selectedFamilyId: familyId,
                    onChanged: (value) {
                      ref.read(selectedFamilyIdProvider.notifier).state = value;
                      ref.read(selectedChildIdProvider.notifier).state = null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: <Widget>[
                      _MetricCard(
                        icon: Icons.child_care,
                        label: '등록된 아이',
                        value: '${children.length}명',
                      ),
                      FutureBuilder<List<FamilyTask>>(
                        future: repo.fetchTasks(familyId),
                        builder: (context, taskSnapshot) {
                          final tasks = taskSnapshot.data ?? <FamilyTask>[];
                          final pendingCount = tasks
                              .where((task) => !task.isDone)
                              .length;
                          return _MetricCard(
                            icon: Icons.check_circle,
                            label: '오늘 할 일',
                            value: '$pendingCount개',
                          );
                        },
                      ),
                      _MetricCard(
                        icon: Icons.fact_check,
                        label: '기록 모듈',
                        value: '${recordModules.length}종',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '빠른 실행',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: MediaQuery.sizeOf(context).width < 700
                        ? 2
                        : 4,
                    childAspectRatio: 1.2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    children: <Widget>[
                      _QuickNavCard(
                        icon: Icons.timeline,
                        title: '타임라인',
                        onTap: () => context.go('/timeline'),
                      ),
                      _QuickNavCard(
                        icon: Icons.fact_check,
                        title: '기록 허브',
                        onTap: () => context.go('/records'),
                      ),
                      _QuickNavCard(
                        icon: Icons.photo_library,
                        title: '가족 피드',
                        onTap: () => context.go('/feed'),
                      ),
                      _QuickNavCard(
                        icon: Icons.insights,
                        title: '통계',
                        onTap: () => context.go('/stats'),
                      ),
                      _QuickNavCard(
                        icon: Icons.folder_shared,
                        title: '자료실',
                        onTap: () => context.go('/files'),
                      ),
                      _QuickNavCard(
                        icon: Icons.calendar_today,
                        title: '캘린더',
                        onTap: () => context.go('/calendar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '아이별 바로가기',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (children.isEmpty)
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.info_outline),
                        title: Text('등록된 아이가 없습니다.'),
                        subtitle: Text('아이를 추가하면 기록과 통계를 시작할 수 있어요.'),
                      ),
                    )
                  else
                    ...children.map(
                      (child) => Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(child.name.characters.first),
                          ),
                          title: Text(child.name),
                          subtitle: Text('나이 ${child.ageInMonths}개월'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            ref.read(selectedChildIdProvider.notifier).state =
                                child.id;
                            context.go('/children/${child.id}');
                          },
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class FamilyHubScreen extends ConsumerStatefulWidget {
  const FamilyHubScreen({super.key});

  @override
  ConsumerState<FamilyHubScreen> createState() => _FamilyHubScreenState();
}

class _FamilyHubScreenState extends ConsumerState<FamilyHubScreen> {
  Future<void> _createFamily() async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('새 가족 만들기'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              decoration: const InputDecoration(labelText: '가족 이름'),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? '이름을 입력하세요.' : null,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) {
                  return;
                }
                Navigator.pop(context, controller.text.trim());
              },
              child: const Text('생성'),
            ),
          ],
        );
      },
    );

    if (name == null) {
      return;
    }

    try {
      final family = await ref.read(growRepositoryProvider).createFamily(name);
      if (!mounted) {
        return;
      }
      ref.read(selectedFamilyIdProvider.notifier).state = family.id;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('가족이 생성되었습니다.')));
      setState(() {});
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('생성 실패: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(growRepositoryProvider);
    final selectedFamilyId = ref.watch(selectedFamilyIdProvider);

    return GrowScaffold(
      title: '가족 관리',
      actions: <Widget>[
        IconButton(
          tooltip: '구성원 관리',
          onPressed: () => context.go('/family/members'),
          icon: const Icon(Icons.manage_accounts),
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createFamily,
        icon: const Icon(Icons.add),
        label: const Text('가족 추가'),
      ),
      child: FutureBuilder<List<Family>>(
        future: repo.fetchFamilies(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final families = snapshot.data ?? <Family>[];
          if (families.isEmpty) {
            return _EmptyState(
              icon: Icons.group,
              title: '생성된 가족이 없습니다',
              message: '첫 가족을 만들고 초대 기능을 사용해보세요.',
              actionLabel: '가족 만들기',
              onAction: _createFamily,
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              const _InfoBanner(
                message: '가족 단위 워크스페이스를 분리해 사용하면 기록, 공유, 통계 권한이 자동 분리됩니다.',
              ),
              const SizedBox(height: 12),
              ...families.map(
                (family) => Card(
                  child: ListTile(
                    leading: Icon(
                      selectedFamilyId == family.id
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                    ),
                    title: Text(family.name),
                    subtitle: Text(
                      '생성일 ${DateFormat('yyyy.MM.dd').format(family.createdAt)}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      ref.read(selectedFamilyIdProvider.notifier).state =
                          family.id;
                      ref.read(selectedChildIdProvider.notifier).state = null;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${family.name} 선택됨')),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => context.go('/family/invite'),
                icon: const Icon(Icons.person_add),
                label: const Text('가족 구성원 초대'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ManageMembersScreen extends ConsumerWidget {
  const ManageMembersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '구성원 관리',
      child: familyId == null
          ? _EmptyState(
              icon: Icons.group_off,
              title: '선택된 가족이 없습니다',
              message: '먼저 가족을 선택해주세요.',
              actionLabel: '가족으로 이동',
              onAction: () => context.go('/family'),
            )
          : FutureBuilder<List<FamilyMember>>(
              future: repo.fetchMembers(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final members = snapshot.data ?? <FamilyMember>[];
                if (members.isEmpty) {
                  return _EmptyState(
                    icon: Icons.person_off,
                    title: '구성원이 없습니다',
                    message: '초대 기능으로 보호자를 추가하세요.',
                    actionLabel: '초대하기',
                    onAction: () => context.go('/family/invite'),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    ...members.map(
                      (member) => Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                          title: Text(member.displayName),
                          subtitle: Text(member.email),
                          trailing: Chip(label: Text(member.role)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/family/invite'),
                      icon: const Icon(Icons.person_add_alt_1),
                      label: const Text('새 구성원 초대'),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class InviteMemberScreen extends ConsumerStatefulWidget {
  const InviteMemberScreen({super.key});

  @override
  ConsumerState<InviteMemberScreen> createState() => _InviteMemberScreenState();
}

class _InviteMemberScreenState extends ConsumerState<InviteMemberScreen> {
  final _emailController = TextEditingController();
  String _role = 'editor';
  bool _sending = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _invite() async {
    final familyId = ref.read(selectedFamilyIdProvider);
    final email = _emailController.text.trim();

    if (familyId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('먼저 가족을 선택하세요.')));
      return;
    }
    if (!email.contains('@')) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('유효한 이메일을 입력하세요.')));
      return;
    }

    setState(() => _sending = true);
    try {
      await ref
          .read(growRepositoryProvider)
          .inviteMember(familyId: familyId, email: email, role: _role);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('초대 요청을 보냈습니다.')));
      context.go('/family/members');
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('초대 실패: $error')));
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GrowScaffold(
      title: '구성원 초대',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: '이메일',
              hintText: 'example@email.com',
              prefixIcon: Icon(Icons.email),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: const InputDecoration(
              labelText: '권한',
              prefixIcon: Icon(Icons.security),
            ),
            items: const <DropdownMenuItem<String>>[
              DropdownMenuItem(value: 'owner', child: Text('Owner')),
              DropdownMenuItem(value: 'editor', child: Text('Editor')),
              DropdownMenuItem(value: 'viewer', child: Text('Viewer')),
            ],
            onChanged: (value) => setState(() => _role = value ?? 'editor'),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _sending ? null : _invite,
            icon: const Icon(Icons.send),
            label: Text(_sending ? '전송 중...' : '초대 보내기'),
          ),
        ],
      ),
    );
  }
}

class ChildrenScreen extends ConsumerWidget {
  const ChildrenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '아이 관리',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/children/new'),
        icon: const Icon(Icons.person_add),
        label: const Text('아이 추가'),
      ),
      child: familyId == null
          ? _EmptyState(
              icon: Icons.child_friendly,
              title: '가족을 먼저 선택하세요',
              message: '아이 등록은 가족 단위로 관리됩니다.',
              actionLabel: '가족으로 이동',
              onAction: () => context.go('/family'),
            )
          : FutureBuilder<List<ChildProfile>>(
              future: repo.fetchChildren(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final children = snapshot.data ?? <ChildProfile>[];
                if (children.isEmpty) {
                  return _EmptyState(
                    icon: Icons.child_care,
                    title: '등록된 아이가 없습니다',
                    message: '아이를 추가하고 기록을 시작해보세요.',
                    actionLabel: '아이 추가',
                    onAction: () => context.go('/children/new'),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    ...children.map(
                      (child) => Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          leading: CircleAvatar(
                            radius: 24,
                            child: Text(child.name.characters.first),
                          ),
                          title: Text(child.name),
                          subtitle: Text(
                            '${child.gender} · ${child.ageInMonths}개월\n${DateFormat('yyyy.MM.dd').format(child.birthDate)} 출생',
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            ref.read(selectedChildIdProvider.notifier).state =
                                child.id;
                            context.go('/children/${child.id}');
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class AddChildScreen extends ConsumerStatefulWidget {
  const AddChildScreen({super.key});

  @override
  ConsumerState<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends ConsumerState<AddChildScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _birthDate = DateTime.now().subtract(const Duration(days: 365));
  String _gender = 'unspecified';
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final selected = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDate: _birthDate,
    );
    if (selected != null) {
      setState(() => _birthDate = selected);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final familyId = ref.read(selectedFamilyIdProvider);
    if (familyId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('가족을 먼저 선택하세요.')));
      return;
    }

    setState(() => _saving = true);
    try {
      final child = await ref
          .read(growRepositoryProvider)
          .addChild(
            familyId: familyId,
            name: _nameController.text.trim(),
            birthDate: _birthDate,
            gender: _gender,
            notes: _notesController.text.trim().isEmpty
                ? null
                : _notesController.text.trim(),
          );
      if (!mounted) {
        return;
      }
      ref.read(selectedChildIdProvider.notifier).state = child.id;
      context.go('/children/${child.id}');
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('저장 실패: $error')));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GrowScaffold(
      title: '아이 추가',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: '이름',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? '이름을 입력하세요.'
                      : null,
                ),
                const SizedBox(height: 12),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  leading: const Icon(Icons.cake_outlined),
                  title: const Text('생년월일'),
                  subtitle: Text(DateFormat('yyyy.MM.dd').format(_birthDate)),
                  trailing: TextButton(
                    onPressed: _pickBirthDate,
                    child: const Text('선택'),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  decoration: const InputDecoration(
                    labelText: '성별',
                    prefixIcon: Icon(Icons.wc_outlined),
                  ),
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem(value: 'male', child: Text('남아')),
                    DropdownMenuItem(value: 'female', child: Text('여아')),
                    DropdownMenuItem(
                      value: 'unspecified',
                      child: Text('선택 안 함'),
                    ),
                  ],
                  onChanged: (value) =>
                      setState(() => _gender = value ?? 'unspecified'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  minLines: 3,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: '메모',
                    hintText: '알레르기/수면패턴/주의사항',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(_saving ? '저장 중...' : '저장'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ChildDetailScreen extends ConsumerWidget {
  const ChildDetailScreen({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '아이 상세',
      actions: <Widget>[
        IconButton(
          tooltip: '성장 차트',
          onPressed: () => context.go('/children/$childId/growth'),
          icon: const Icon(Icons.show_chart),
        ),
      ],
      child: familyId == null
          ? _EmptyState(
              icon: Icons.family_restroom,
              title: '가족 선택 필요',
              message: '가족을 선택한 뒤 이용하세요.',
              actionLabel: '가족으로 이동',
              onAction: () => context.go('/family'),
            )
          : FutureBuilder<List<ChildProfile>>(
              future: repo.fetchChildren(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                ChildProfile? child;
                for (final candidate in snapshot.data ?? <ChildProfile>[]) {
                  if (candidate.id == childId) {
                    child = candidate;
                    break;
                  }
                }
                if (child == null) {
                  return _EmptyState(
                    icon: Icons.error_outline,
                    title: '아이 정보를 찾지 못했습니다',
                    message: '목록에서 다시 선택해주세요.',
                    actionLabel: '아이 목록',
                    onAction: () => context.go('/children'),
                  );
                }

                ref.read(selectedChildIdProvider.notifier).state = child.id;

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: <Widget>[
                            CircleAvatar(
                              radius: 30,
                              child: Text(
                                child.name.characters.first,
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    child.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text('나이 ${child.ageInMonths}개월'),
                                  Text(
                                    '출생 ${DateFormat('yyyy.MM.dd').format(child.birthDate)}',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if ((child.notes ?? '').isNotEmpty)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.sticky_note_2),
                          title: const Text('메모'),
                          subtitle: Text(child.notes!),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      '자주 쓰는 기록',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: recordModules.take(8).map((module) {
                        return ActionChip(
                          avatar: Icon(module.icon, size: 18),
                          label: Text(module.title),
                          onPressed: () => context.go('/records/${module.id}'),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => context.go('/stats'),
                      icon: const Icon(Icons.analytics_outlined),
                      label: const Text('아이 통계 보기'),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class ChildGrowthScreen extends ConsumerWidget {
  const ChildGrowthScreen({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '성장 차트',
      child: familyId == null
          ? const Center(child: Text('가족 선택이 필요합니다.'))
          : FutureBuilder<List<RecordEntry>>(
              future: repo.fetchRecords(childId: childId, recordType: 'growth'),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final records = snapshot.data ?? <RecordEntry>[];
                if (records.isEmpty) {
                  return _EmptyState(
                    icon: Icons.show_chart,
                    title: '성장 기록이 없습니다',
                    message: '성장 모듈에서 키/몸무게를 기록하면 차트가 생성됩니다.',
                    actionLabel: '성장 기록 추가',
                    onAction: () => context.go('/records/growth/new'),
                  );
                }

                final sorted = records.toList()
                  ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    Text(
                      '최근 성장 추세',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _MiniBarChart(
                      values: sorted.map((record) {
                        final value = record.payload['value'];
                        return _tryParseDouble(value) ?? 0;
                      }).toList(),
                      labels: sorted
                          .map((e) => _dayFormat.format(e.occurredAt))
                          .toList(),
                      color: moduleById('growth').color,
                    ),
                    const SizedBox(height: 12),
                    ...sorted.reversed.map(
                      (record) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.straighten),
                          title: Text(record.summary),
                          subtitle: Text(_dateFormat.format(record.occurredAt)),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class TimelineScreen extends ConsumerWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '통합 타임라인',
      child: familyId == null
          ? _EmptyState(
              icon: Icons.timeline,
              title: '가족을 먼저 선택하세요',
              message: '타임라인은 가족 단위로 합쳐서 보여줍니다.',
              actionLabel: '가족 선택',
              onAction: () => context.go('/family'),
            )
          : FutureBuilder<List<RecordEntry>>(
              future: repo.fetchTimeline(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final timeline = snapshot.data ?? <RecordEntry>[];
                if (timeline.isEmpty) {
                  return _EmptyState(
                    icon: Icons.event_busy,
                    title: '기록이 없습니다',
                    message: '기록을 추가하면 시간순으로 표시됩니다.',
                    actionLabel: '기록 허브 이동',
                    onAction: () => context.go('/records'),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: timeline.length,
                  itemBuilder: (context, index) {
                    final record = timeline[index];
                    final module = moduleById(record.recordType);
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: module.color.withValues(alpha: 0.2),
                          child: Icon(module.icon, color: module.color),
                        ),
                        title: Text(module.title),
                        subtitle: Text(
                          '${record.summary}\n${_dateFormat.format(record.occurredAt)}',
                        ),
                        isThreeLine: true,
                        onTap: () => context.go('/records/${module.id}'),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

class RecordsHubScreen extends ConsumerWidget {
  const RecordsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GrowScaffold(
      title: '기록 허브',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const _InfoBanner(
            message: '18개 기록 모듈을 제공합니다. 각 모듈은 목록/추가/통계 화면으로 구성됩니다.',
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: () => context.go('/records/export'),
              icon: const Icon(Icons.table_view),
              label: const Text('기록 CSV 내보내기'),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => context.go('/records/filter'),
              icon: const Icon(Icons.filter_alt_outlined),
              label: const Text('고급 필터 보기'),
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.sizeOf(context).width < 780 ? 2 : 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.95,
            ),
            itemCount: recordModules.length,
            itemBuilder: (context, index) {
              final module = recordModules[index];
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.go('/records/${module.id}'),
                child: Ink(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: module.color.withValues(alpha: 0.14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        CircleAvatar(
                          backgroundColor: module.color,
                          foregroundColor: Colors.white,
                          child: Icon(module.icon),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          module.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          module.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            TextButton(
                              onPressed: () =>
                                  context.go('/records/${module.id}/new'),
                              child: const Text('추가'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  context.go('/records/${module.id}/stats'),
                              child: const Text('통계'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class RecordListScreen extends ConsumerWidget {
  const RecordListScreen({super.key, required this.moduleId});

  final String moduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final module = moduleById(moduleId);
    final familyId = ref.watch(selectedFamilyIdProvider);
    final childId = ref.watch(selectedChildIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '${module.title} 기록',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/records/$moduleId/new'),
        icon: const Icon(Icons.add),
        label: const Text('기록 추가'),
      ),
      child: familyId == null
          ? _EmptyState(
              icon: module.icon,
              title: '가족/아이 선택 필요',
              message: '먼저 가족과 아이를 선택해주세요.',
              actionLabel: '아이 목록',
              onAction: () => context.go('/children'),
            )
          : FutureBuilder<List<ChildProfile>>(
              future: repo.fetchChildren(familyId),
              builder: (context, childSnapshot) {
                if (childSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final children = childSnapshot.data ?? <ChildProfile>[];
                if (children.isEmpty) {
                  return _EmptyState(
                    icon: Icons.child_care,
                    title: '아이가 없습니다',
                    message: '아이 등록 후 기록을 시작할 수 있습니다.',
                    actionLabel: '아이 추가',
                    onAction: () => context.go('/children/new'),
                  );
                }

                final selectedChildId = childId ?? children.first.id;
                if (childId == null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    ref.read(selectedChildIdProvider.notifier).state =
                        selectedChildId;
                  });
                }

                return Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: DropdownButtonFormField<String>(
                        key: ValueKey(selectedChildId),
                        initialValue: selectedChildId,
                        decoration: const InputDecoration(
                          labelText: '아이 선택',
                          prefixIcon: Icon(Icons.child_care),
                        ),
                        items: children
                            .map(
                              (child) => DropdownMenuItem<String>(
                                value: child.id,
                                child: Text(
                                  '${child.name} (${child.ageInMonths}개월)',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          ref.read(selectedChildIdProvider.notifier).state =
                              value;
                        },
                      ),
                    ),
                    Expanded(
                      child: FutureBuilder<List<RecordEntry>>(
                        future: repo.fetchRecords(
                          childId: selectedChildId,
                          recordType: module.id,
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          final records = snapshot.data ?? <RecordEntry>[];
                          if (records.isEmpty) {
                            return _EmptyState(
                              icon: module.icon,
                              title: '기록이 없습니다',
                              message: '${module.title} 기록을 추가해보세요.',
                              actionLabel: '새 기록',
                              onAction: () =>
                                  context.go('/records/$moduleId/new'),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: records.length,
                            itemBuilder: (context, index) {
                              final record = records[index];
                              return Card(
                                child: ListTile(
                                  leading: Icon(
                                    module.icon,
                                    color: module.color,
                                  ),
                                  title: Text(record.summary),
                                  subtitle: Text(
                                    '${_dateFormat.format(record.occurredAt)}\n${record.payload['note'] ?? ''}',
                                  ),
                                  isThreeLine: true,
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class RecordFormScreen extends ConsumerStatefulWidget {
  const RecordFormScreen({super.key, required this.moduleId});

  final String moduleId;

  @override
  ConsumerState<RecordFormScreen> createState() => _RecordFormScreenState();
}

class _RecordFormScreenState extends ConsumerState<RecordFormScreen> {
  final _valueController = TextEditingController();
  final _unitController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _occurredAt = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _unitController.text = moduleById(widget.moduleId).unitHint;
  }

  @override
  void dispose() {
    _valueController.dispose();
    _unitController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) {
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
    );
    if (time == null) {
      return;
    }

    setState(() {
      _occurredAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    final familyId = ref.read(selectedFamilyIdProvider);
    final childId = ref.read(selectedChildIdProvider);

    if (familyId == null || childId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('가족과 아이를 먼저 선택하세요.')));
      return;
    }

    if (_valueController.text.trim().isEmpty &&
        _noteController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('값 또는 메모를 입력하세요.')));
      return;
    }

    setState(() => _saving = true);

    try {
      await ref
          .read(growRepositoryProvider)
          .addRecord(
            familyId: familyId,
            childId: childId,
            recordType: widget.moduleId,
            occurredAt: _occurredAt,
            payload: <String, dynamic>{
              'value': _valueController.text.trim(),
              'unit': _unitController.text.trim(),
              'note': _noteController.text.trim(),
            },
          );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('기록이 저장되었습니다.')));
      context.go('/records/${widget.moduleId}');
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('저장 실패: $error')));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final module = moduleById(widget.moduleId);

    return GrowScaffold(
      title: '${module.title} 기록 추가',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Theme.of(context).dividerColor),
            ),
            leading: Icon(module.icon, color: module.color),
            title: const Text('기록 시각'),
            subtitle: Text(_dateFormat.format(_occurredAt)),
            trailing: TextButton(
              onPressed: _pickDateTime,
              child: const Text('변경'),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _valueController,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              labelText: module.primaryLabel,
              hintText: module.unitHint,
              prefixIcon: Icon(module.icon),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _unitController,
            decoration: const InputDecoration(
              labelText: '단위',
              hintText: 'ml, kg, 회, 점수 등',
              prefixIcon: Icon(Icons.straighten),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: '메모',
              hintText: '특이사항을 입력하세요',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.save),
            label: Text(_saving ? '저장 중...' : '저장'),
          ),
        ],
      ),
    );
  }
}

class RecordStatsScreen extends ConsumerWidget {
  const RecordStatsScreen({super.key, required this.moduleId});

  final String moduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final module = moduleById(moduleId);
    final childId = ref.watch(selectedChildIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '${module.title} 통계',
      child: childId == null
          ? _EmptyState(
              icon: module.icon,
              title: '아이를 선택하세요',
              message: '아이 선택 후 통계를 확인할 수 있습니다.',
              actionLabel: '아이 목록',
              onAction: () => context.go('/children'),
            )
          : FutureBuilder<List<RecordEntry>>(
              future: repo.fetchRecords(childId: childId, recordType: moduleId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final records = snapshot.data ?? <RecordEntry>[];
                if (records.isEmpty) {
                  return _EmptyState(
                    icon: module.icon,
                    title: '통계 데이터가 없습니다',
                    message: '기록이 누적되면 통계가 생성됩니다.',
                    actionLabel: '기록 추가',
                    onAction: () => context.go('/records/$moduleId/new'),
                  );
                }

                final sorted = records.toList()
                  ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
                final labels = sorted
                    .map((record) => _dayFormat.format(record.occurredAt))
                    .toList();
                final values = sorted
                    .map(
                      (record) => _tryParseDouble(record.payload['value']) ?? 0,
                    )
                    .toList();

                final total = values.fold<double>(
                  0,
                  (sum, value) => sum + value,
                );
                final avg = values.isEmpty ? 0 : total / values.length;

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: <Widget>[
                        _MetricCard(
                          icon: Icons.numbers,
                          label: '총 기록',
                          value: '${records.length}건',
                        ),
                        _MetricCard(
                          icon: Icons.summarize,
                          label: '누적 값',
                          value: total.toStringAsFixed(1),
                        ),
                        _MetricCard(
                          icon: Icons.functions,
                          label: '평균 값',
                          value: avg.toStringAsFixed(1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '추세 그래프',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _MiniBarChart(
                      values: values,
                      labels: labels,
                      color: module.color,
                    ),
                    const SizedBox(height: 16),
                    ...sorted.reversed
                        .take(12)
                        .map(
                          (record) => Card(
                            child: ListTile(
                              leading: Icon(module.icon, color: module.color),
                              title: Text(record.summary),
                              subtitle: Text(
                                _dateFormat.format(record.occurredAt),
                              ),
                            ),
                          ),
                        ),
                  ],
                );
              },
            ),
    );
  }
}

class RecordsExportScreen extends ConsumerWidget {
  const RecordsExportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '기록 CSV 내보내기',
      child: familyId == null
          ? _EmptyState(
              icon: Icons.table_view,
              title: '가족을 먼저 선택하세요',
              message: '선택된 가족의 전체 기록을 CSV로 내보낼 수 있습니다.',
              actionLabel: '가족 선택',
              onAction: () => context.go('/family'),
            )
          : FutureBuilder<List<RecordEntry>>(
              future: repo.fetchTimeline(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final records = snapshot.data ?? <RecordEntry>[];
                if (records.isEmpty) {
                  return _EmptyState(
                    icon: Icons.dataset,
                    title: '내보낼 기록이 없습니다',
                    message: '기록이 쌓이면 CSV로 추출할 수 있습니다.',
                    actionLabel: '기록 허브',
                    onAction: () => context.go('/records'),
                  );
                }

                final csv = _toCsv(records);
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    _InfoBanner(
                      message: '총 ${records.length}건 기록을 CSV 문자열로 생성했습니다.',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        FilledButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: csv));
                            if (!context.mounted) {
                              return;
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('CSV를 클립보드에 복사했습니다.'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy),
                          label: const Text('클립보드 복사'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.go('/search'),
                          icon: const Icon(Icons.search),
                          label: const Text('기록 검색 이동'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Theme.of(context).dividerColor,
                        ),
                      ),
                      child: SelectableText(
                        csv,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  String _toCsv(List<RecordEntry> records) {
    final sorted = records.toList()
      ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    final buffer = StringBuffer(
      'record_id,family_id,child_id,record_type,occurred_at,value,unit,note\n',
    );
    for (final record in sorted) {
      final value = _escapeCsv(record.payload['value']?.toString() ?? '');
      final unit = _escapeCsv(record.payload['unit']?.toString() ?? '');
      final note = _escapeCsv(record.payload['note']?.toString() ?? '');
      buffer.writeln(
        '${record.id},${record.familyId},${record.childId},${record.recordType},'
        '${record.occurredAt.toIso8601String()},$value,$unit,$note',
      );
    }
    return buffer.toString();
  }

  String _escapeCsv(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }
}

class RecordsFilterScreen extends ConsumerStatefulWidget {
  const RecordsFilterScreen({super.key});

  @override
  ConsumerState<RecordsFilterScreen> createState() =>
      _RecordsFilterScreenState();
}

class _RecordsFilterScreenState extends ConsumerState<RecordsFilterScreen> {
  String _moduleId = 'all';
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '기록 고급 필터',
      child: familyId == null
          ? _EmptyState(
              icon: Icons.filter_alt_outlined,
              title: '가족을 먼저 선택하세요',
              message: '필터는 선택된 가족의 통합 기록을 대상으로 동작합니다.',
              actionLabel: '가족 선택',
              onAction: () => context.go('/family'),
            )
          : Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          key: ValueKey(_moduleId),
                          initialValue: _moduleId,
                          decoration: const InputDecoration(
                            labelText: '기록 모듈',
                            prefixIcon: Icon(Icons.category),
                          ),
                          items: <DropdownMenuItem<String>>[
                            const DropdownMenuItem(
                              value: 'all',
                              child: Text('전체 모듈'),
                            ),
                            ...recordModules.map(
                              (module) => DropdownMenuItem(
                                value: module.id,
                                child: Text(module.title),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() => _moduleId = value ?? 'all');
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          key: ValueKey(_days),
                          initialValue: _days,
                          decoration: const InputDecoration(
                            labelText: '기간',
                            prefixIcon: Icon(Icons.date_range),
                          ),
                          items: const <DropdownMenuItem<int>>[
                            DropdownMenuItem(value: 7, child: Text('최근 7일')),
                            DropdownMenuItem(value: 30, child: Text('최근 30일')),
                            DropdownMenuItem(value: 90, child: Text('최근 90일')),
                          ],
                          onChanged: (value) {
                            setState(() => _days = value ?? 30);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: FutureBuilder<List<RecordEntry>>(
                    future: repo.fetchTimeline(familyId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final all = snapshot.data ?? <RecordEntry>[];
                      final from = DateTime.now().subtract(
                        Duration(days: _days),
                      );
                      final filtered =
                          all.where((record) {
                            final byDate = record.occurredAt.isAfter(from);
                            final byModule =
                                _moduleId == 'all' ||
                                record.recordType == _moduleId;
                            return byDate && byModule;
                          }).toList()..sort(
                            (a, b) => b.occurredAt.compareTo(a.occurredAt),
                          );

                      if (filtered.isEmpty) {
                        return _EmptyState(
                          icon: Icons.filter_alt,
                          title: '조건에 맞는 기록이 없습니다',
                          message: '필터 조건을 바꿔 다시 조회해보세요.',
                          actionLabel: '기록 허브',
                          onAction: () => context.go('/records'),
                        );
                      }

                      return ListView(
                        padding: const EdgeInsets.all(16),
                        children: <Widget>[
                          _InfoBanner(message: '필터 결과 ${filtered.length}건'),
                          const SizedBox(height: 10),
                          ...filtered.map((record) {
                            final module = moduleById(record.recordType);
                            return Card(
                              child: ListTile(
                                leading: Icon(module.icon, color: module.color),
                                title: Text(module.title),
                                subtitle: Text(
                                  '${record.summary}\n${_dateFormat.format(record.occurredAt)}',
                                ),
                                isThreeLine: true,
                                onTap: () =>
                                    context.go('/records/${module.id}'),
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '가족 피드',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/feed/compose'),
        icon: const Icon(Icons.edit),
        label: const Text('글 작성'),
      ),
      child: familyId == null
          ? _EmptyState(
              icon: Icons.photo_library,
              title: '가족을 선택하세요',
              message: '가족별로 공유 피드를 사용합니다.',
              actionLabel: '가족 선택',
              onAction: () => context.go('/family'),
            )
          : FutureBuilder<List<FeedPost>>(
              future: repo.fetchPosts(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final posts = snapshot.data ?? <FeedPost>[];
                if (posts.isEmpty) {
                  return _EmptyState(
                    icon: Icons.forum,
                    title: '공유 게시글이 없습니다',
                    message: '첫 게시글을 작성해보세요.',
                    actionLabel: '글 작성',
                    onAction: () => context.go('/feed/compose'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const CircleAvatar(
                                  radius: 16,
                                  child: Icon(Icons.person, size: 18),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    post.authorName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  _dateFormat.format(post.createdAt),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(post.content),
                            if (post.imageUrl != null) ...<Widget>[
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: _buildPostImage(post.imageUrl!),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.favorite_border,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text('${post.likeCount}'),
                                const SizedBox(width: 14),
                                const Icon(Icons.chat_bubble_outline, size: 18),
                                const SizedBox(width: 4),
                                Text('${post.commentCount}'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildPostImage(String url) {
    if (url.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        height: 220,
        width: double.infinity,
        placeholder: (context, _) => const SizedBox(
          height: 220,
          child: Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, _, _) => const SizedBox(
          height: 220,
          child: Center(child: Icon(Icons.broken_image)),
        ),
      );
    }

    final file = File(url);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.cover,
        height: 220,
        width: double.infinity,
      );
    }

    return const SizedBox(
      height: 220,
      child: Center(child: Icon(Icons.image_not_supported)),
    );
  }
}

class ComposePostScreen extends ConsumerStatefulWidget {
  const ComposePostScreen({super.key});

  @override
  ConsumerState<ComposePostScreen> createState() => _ComposePostScreenState();
}

class _ComposePostScreenState extends ConsumerState<ComposePostScreen> {
  final _contentController = TextEditingController();
  String? _imagePath;
  bool _saving = false;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2048,
      imageQuality: 85,
    );
    if (file == null) {
      return;
    }
    setState(() => _imagePath = file.path);
  }

  Future<void> _save() async {
    final familyId = ref.read(selectedFamilyIdProvider);
    if (familyId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('가족을 먼저 선택하세요.')));
      return;
    }
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('내용을 입력하세요.')));
      return;
    }

    setState(() => _saving = true);
    try {
      await ref
          .read(growRepositoryProvider)
          .createPost(
            familyId: familyId,
            content: content,
            imagePath: _imagePath,
          );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('게시글이 등록되었습니다.')));
      context.go('/feed');
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('등록 실패: $error')));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GrowScaffold(
      title: '게시글 작성',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _contentController,
            minLines: 5,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: '내용',
              hintText: '오늘의 육아 기록이나 사진 설명을 남겨보세요.',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          if (_imagePath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(_imagePath!),
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('사진 선택'),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.send),
            label: Text(_saving ? '게시 중...' : '게시하기'),
          ),
        ],
      ),
    );
  }
}

class FileVaultScreen extends ConsumerStatefulWidget {
  const FileVaultScreen({super.key});

  @override
  ConsumerState<FileVaultScreen> createState() => _FileVaultScreenState();
}

class _FileVaultScreenState extends ConsumerState<FileVaultScreen> {
  bool _uploading = false;

  Future<void> _upload() async {
    final familyId = ref.read(selectedFamilyIdProvider);
    if (familyId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('가족을 먼저 선택하세요.')));
      return;
    }

    final result = await FilePicker.platform.pickFiles(withData: true);
    if (!mounted) {
      return;
    }
    if (result == null || result.files.isEmpty) {
      return;
    }

    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('파일 데이터를 읽지 못했습니다.')));
      return;
    }

    setState(() => _uploading = true);
    try {
      await ref
          .read(growRepositoryProvider)
          .uploadSharedFile(
            familyId: familyId,
            name: file.name,
            bytes: bytes,
            mimeType: file.extension == null
                ? 'application/octet-stream'
                : 'application/${file.extension}',
          );
      if (!mounted) {
        return;
      }
      setState(() {});
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('업로드 완료')));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('업로드 실패: $error')));
    } finally {
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '공유 자료실',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _uploading ? null : _upload,
        icon: _uploading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.upload_file),
        label: const Text('파일 업로드'),
      ),
      child: familyId == null
          ? const Center(child: Text('가족 선택이 필요합니다.'))
          : FutureBuilder<List<SharedFileItem>>(
              future: repo.fetchSharedFiles(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final files = snapshot.data ?? <SharedFileItem>[];
                if (files.isEmpty) {
                  return _EmptyState(
                    icon: Icons.folder_shared,
                    title: '공유 파일이 없습니다',
                    message: '검진 결과지, 예방접종 서류 등을 공유해보세요.',
                    actionLabel: '업로드',
                    onAction: _upload,
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: files
                      .map(
                        (file) => Card(
                          child: ListTile(
                            leading: const Icon(Icons.insert_drive_file),
                            title: Text(file.name),
                            subtitle: Text(
                              '${file.mimeType}\n업로드: ${_dateFormat.format(file.uploadedAt)}',
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              tooltip: '링크 복사',
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('URL: ${file.url}')),
                                );
                              },
                              icon: const Icon(Icons.link),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
    );
  }
}

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '가족 캘린더',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/calendar/new'),
        icon: const Icon(Icons.add),
        label: const Text('일정 추가'),
      ),
      child: familyId == null
          ? const Center(child: Text('가족 선택이 필요합니다.'))
          : FutureBuilder<List<FamilyEvent>>(
              future: repo.fetchEvents(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final events = snapshot.data ?? <FamilyEvent>[];
                if (events.isEmpty) {
                  return _EmptyState(
                    icon: Icons.calendar_month,
                    title: '등록된 일정이 없습니다',
                    message: '진료, 예방접종, 가족 일정 등을 등록하세요.',
                    actionLabel: '일정 추가',
                    onAction: () => context.go('/calendar/new'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final event = events[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.event_available),
                        title: Text(event.title),
                        subtitle: Text(
                          '${_dateFormat.format(event.startAt)} - ${DateFormat('HH:mm').format(event.endAt)}\n${event.location ?? '-'}',
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

class AddEventScreen extends ConsumerStatefulWidget {
  const AddEventScreen({super.key});

  @override
  ConsumerState<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends ConsumerState<AddEventScreen> {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _start = DateTime.now().add(const Duration(hours: 1));
  DateTime _end = DateTime.now().add(const Duration(hours: 2));

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pick(bool isStart) async {
    final source = isStart ? _start : _end;

    final date = await showDatePicker(
      context: context,
      initialDate: source,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (date == null || !mounted) {
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(source),
    );
    if (time == null) {
      return;
    }

    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isStart) {
        _start = picked;
        if (_end.isBefore(_start)) {
          _end = _start.add(const Duration(hours: 1));
        }
      } else {
        _end = picked;
      }
    });
  }

  Future<void> _save() async {
    final familyId = ref.read(selectedFamilyIdProvider);
    if (familyId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('가족을 선택해주세요.')));
      return;
    }

    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('일정 제목을 입력하세요.')));
      return;
    }

    await ref
        .read(growRepositoryProvider)
        .addEvent(
          familyId: familyId,
          title: title,
          startAt: _start,
          endAt: _end,
          location: _locationController.text.trim().isEmpty
              ? null
              : _locationController.text.trim(),
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        );

    if (!mounted) {
      return;
    }
    context.go('/calendar');
  }

  @override
  Widget build(BuildContext context) {
    return GrowScaffold(
      title: '일정 추가',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: '제목',
              prefixIcon: Icon(Icons.title),
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Theme.of(context).dividerColor),
            ),
            title: const Text('시작'),
            subtitle: Text(_dateFormat.format(_start)),
            trailing: TextButton(
              onPressed: () => _pick(true),
              child: const Text('변경'),
            ),
          ),
          const SizedBox(height: 10),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Theme.of(context).dividerColor),
            ),
            title: const Text('종료'),
            subtitle: Text(_dateFormat.format(_end)),
            trailing: TextButton(
              onPressed: () => _pick(false),
              child: const Text('변경'),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _locationController,
            decoration: const InputDecoration(
              labelText: '장소',
              prefixIcon: Icon(Icons.place_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: '메모',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_alt),
            label: const Text('저장'),
          ),
        ],
      ),
    );
  }
}

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  Future<void> _toggle(FamilyTask task, bool value) async {
    await ref.read(growRepositoryProvider).toggleTask(task.id, value);
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '가족 할 일',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/tasks/new'),
        icon: const Icon(Icons.add_task),
        label: const Text('할 일 추가'),
      ),
      child: familyId == null
          ? const Center(child: Text('가족 선택이 필요합니다.'))
          : FutureBuilder<List<FamilyTask>>(
              future: repo.fetchTasks(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final tasks = snapshot.data ?? <FamilyTask>[];
                if (tasks.isEmpty) {
                  return _EmptyState(
                    icon: Icons.checklist,
                    title: '할 일이 없습니다',
                    message: '예방접종 일정이나 구매할 준비물을 등록해보세요.',
                    actionLabel: '할 일 추가',
                    onAction: () => context.go('/tasks/new'),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: tasks.map((task) {
                    final due = task.dueAt == null
                        ? '-'
                        : DateFormat('MM/dd HH:mm').format(task.dueAt!);
                    return Card(
                      child: CheckboxListTile(
                        value: task.isDone,
                        onChanged: (value) => _toggle(task, value ?? false),
                        title: Text(task.title),
                        subtitle: Text('마감: $due · 우선순위: ${task.priority}'),
                        secondary: Icon(
                          task.priority == 'high'
                              ? Icons.priority_high
                              : Icons.low_priority,
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    );
                  }).toList(),
                );
              },
            ),
    );
  }
}

class AddTaskScreen extends ConsumerStatefulWidget {
  const AddTaskScreen({super.key});

  @override
  ConsumerState<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends ConsumerState<AddTaskScreen> {
  final _titleController = TextEditingController();
  final _assigneeController = TextEditingController();
  String _priority = 'normal';
  DateTime? _dueAt;

  @override
  void dispose() {
    _titleController.dispose();
    _assigneeController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 12, minute: 0),
    );
    if (time == null) {
      return;
    }
    setState(() {
      _dueAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    final familyId = ref.read(selectedFamilyIdProvider);
    final title = _titleController.text.trim();
    if (familyId == null || title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('가족과 제목을 확인하세요.')));
      return;
    }

    await ref
        .read(growRepositoryProvider)
        .addTask(
          familyId: familyId,
          title: title,
          priority: _priority,
          dueAt: _dueAt,
          assignee: _assigneeController.text.trim().isEmpty
              ? null
              : _assigneeController.text.trim(),
        );

    if (!mounted) {
      return;
    }
    context.go('/tasks');
  }

  @override
  Widget build(BuildContext context) {
    return GrowScaffold(
      title: '할 일 추가',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: '할 일 제목',
              prefixIcon: Icon(Icons.task_alt),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _assigneeController,
            decoration: const InputDecoration(
              labelText: '담당자',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _priority,
            decoration: const InputDecoration(
              labelText: '우선순위',
              prefixIcon: Icon(Icons.priority_high),
            ),
            items: const <DropdownMenuItem<String>>[
              DropdownMenuItem(value: 'low', child: Text('Low')),
              DropdownMenuItem(value: 'normal', child: Text('Normal')),
              DropdownMenuItem(value: 'high', child: Text('High')),
            ],
            onChanged: (value) => setState(() => _priority = value ?? 'normal'),
          ),
          const SizedBox(height: 12),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Theme.of(context).dividerColor),
            ),
            title: const Text('마감일'),
            subtitle: Text(
              _dueAt == null ? '미설정' : _dateFormat.format(_dueAt!),
            ),
            trailing: TextButton(
              onPressed: _pickDueDate,
              child: const Text('선택'),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('저장'),
          ),
        ],
      ),
    );
  }
}

class StatsOverviewScreen extends ConsumerWidget {
  const StatsOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childId = ref.watch(selectedChildIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '아이별 통계',
      actions: <Widget>[
        IconButton(
          tooltip: '주간 리포트',
          onPressed: () => context.go('/stats/weekly'),
          icon: const Icon(Icons.view_week),
        ),
        IconButton(
          tooltip: '월간 리포트',
          onPressed: () => context.go('/stats/monthly'),
          icon: const Icon(Icons.calendar_view_month),
        ),
        IconButton(
          tooltip: '통계 내보내기',
          onPressed: () => context.go('/stats/export'),
          icon: const Icon(Icons.download_outlined),
        ),
      ],
      child: childId == null
          ? _EmptyState(
              icon: Icons.analytics,
              title: '아이를 선택하세요',
              message: '아이를 선택하면 기록 모듈별 통계를 집계합니다.',
              actionLabel: '아이 목록',
              onAction: () => context.go('/children'),
            )
          : FutureBuilder<Map<String, int>>(
              future: repo.fetchRecordSummary(childId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final summary = snapshot.data ?? <String, int>{};
                if (summary.isEmpty) {
                  return _EmptyState(
                    icon: Icons.data_usage,
                    title: '통계 데이터가 없습니다',
                    message: '기록이 쌓이면 모듈별 빈도를 볼 수 있습니다.',
                    actionLabel: '기록 허브',
                    onAction: () => context.go('/records'),
                  );
                }

                final entries = summary.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value));
                final values = entries.map((e) => e.value.toDouble()).toList();
                final labels = entries
                    .map((e) => moduleById(e.key).title)
                    .toList();

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    _MiniBarChart(
                      values: values,
                      labels: labels,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 14),
                    ...entries.map((entry) {
                      final module = moduleById(entry.key);
                      return Card(
                        child: ListTile(
                          leading: Icon(module.icon, color: module.color),
                          title: Text(module.title),
                          subtitle: Text(module.description),
                          trailing: Text('${entry.value}건'),
                          onTap: () =>
                              context.go('/records/${module.id}/stats'),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: () => context.go('/stats/compare'),
                      icon: const Icon(Icons.compare_arrows),
                      label: const Text('아이 비교 분석'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/stats/trend'),
                      icon: const Icon(Icons.stacked_line_chart),
                      label: const Text('추세 분석'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/stats/insights'),
                      icon: const Icon(Icons.tips_and_updates_outlined),
                      label: const Text('인사이트'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/stats/export'),
                      icon: const Icon(Icons.upload_file_outlined),
                      label: const Text('통계 리포트 내보내기'),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class WeeklyReportScreen extends ConsumerWidget {
  const WeeklyReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '주간 리포트',
      child: familyId == null
          ? const Center(child: Text('가족 선택이 필요합니다.'))
          : FutureBuilder<List<RecordEntry>>(
              future: repo.fetchTimeline(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final now = DateTime.now();
                final weekStart = now.subtract(const Duration(days: 7));
                final weekly = (snapshot.data ?? <RecordEntry>[])
                    .where((record) => record.occurredAt.isAfter(weekStart))
                    .toList();

                final byType = <String, int>{};
                for (final record in weekly) {
                  byType.update(
                    record.recordType,
                    (value) => value + 1,
                    ifAbsent: () => 1,
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    _InfoBanner(
                      message:
                          '지난 7일(${DateFormat('MM.dd').format(weekStart)}~${DateFormat('MM.dd').format(now)}) 기록 ${weekly.length}건',
                    ),
                    const SizedBox(height: 12),
                    ...byType.entries.map((entry) {
                      final module = moduleById(entry.key);
                      return Card(
                        child: ListTile(
                          leading: Icon(module.icon, color: module.color),
                          title: Text(module.title),
                          trailing: Text('${entry.value}건'),
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.go('/timeline'),
                      child: const Text('전체 타임라인 보기'),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class MonthlyReportScreen extends ConsumerWidget {
  const MonthlyReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '월간 리포트',
      child: familyId == null
          ? const Center(child: Text('가족 선택이 필요합니다.'))
          : FutureBuilder<List<RecordEntry>>(
              future: repo.fetchTimeline(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final now = DateTime.now();
                final monthStart = DateTime(now.year, now.month, 1);
                final monthly = (snapshot.data ?? <RecordEntry>[])
                    .where((record) => record.occurredAt.isAfter(monthStart))
                    .toList();

                final counts = <String, int>{};
                final daily = <String, int>{};
                for (final record in monthly) {
                  counts.update(
                    record.recordType,
                    (value) => value + 1,
                    ifAbsent: () => 1,
                  );
                  final day = DateFormat('MM/dd').format(record.occurredAt);
                  daily.update(day, (value) => value + 1, ifAbsent: () => 1);
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    _MetricCard(
                      icon: Icons.today,
                      label: '이번 달 기록',
                      value: '${monthly.length}건',
                    ),
                    const SizedBox(height: 12),
                    if (daily.isNotEmpty)
                      _MiniBarChart(
                        values: daily.values.map((e) => e.toDouble()).toList(),
                        labels: daily.keys.toList(),
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    const SizedBox(height: 12),
                    ...counts.entries.map((entry) {
                      final module = moduleById(entry.key);
                      return ListTile(
                        leading: Icon(module.icon),
                        title: Text(module.title),
                        trailing: Text('${entry.value}건'),
                      );
                    }),
                  ],
                );
              },
            ),
    );
  }
}

class StatsTrendScreen extends ConsumerStatefulWidget {
  const StatsTrendScreen({super.key});

  @override
  ConsumerState<StatsTrendScreen> createState() => _StatsTrendScreenState();
}

class _StatsTrendScreenState extends ConsumerState<StatsTrendScreen> {
  int _days = 30;
  String _moduleId = 'all';

  @override
  Widget build(BuildContext context) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '추세 분석',
      child: familyId == null
          ? _EmptyState(
              icon: Icons.stacked_line_chart,
              title: '가족 선택이 필요합니다',
              message: '추세 분석은 가족 타임라인 기록을 기준으로 계산됩니다.',
              actionLabel: '가족 선택',
              onAction: () => context.go('/family'),
            )
          : Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          key: ValueKey(_days),
                          initialValue: _days,
                          decoration: const InputDecoration(
                            labelText: '기간',
                            prefixIcon: Icon(Icons.date_range_outlined),
                          ),
                          items: const <DropdownMenuItem<int>>[
                            DropdownMenuItem(value: 7, child: Text('최근 7일')),
                            DropdownMenuItem(value: 30, child: Text('최근 30일')),
                            DropdownMenuItem(value: 90, child: Text('최근 90일')),
                          ],
                          onChanged: (value) =>
                              setState(() => _days = value ?? 30),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          key: ValueKey(_moduleId),
                          initialValue: _moduleId,
                          decoration: const InputDecoration(
                            labelText: '모듈',
                            prefixIcon: Icon(Icons.tune_outlined),
                          ),
                          items: <DropdownMenuItem<String>>[
                            const DropdownMenuItem(
                              value: 'all',
                              child: Text('전체'),
                            ),
                            ...recordModules.map(
                              (module) => DropdownMenuItem(
                                value: module.id,
                                child: Text(module.title),
                              ),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _moduleId = value ?? 'all'),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: FutureBuilder<List<RecordEntry>>(
                    future: repo.fetchTimeline(familyId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final all = snapshot.data ?? <RecordEntry>[];
                      final from = DateTime.now().subtract(
                        Duration(days: _days),
                      );
                      final filtered = all.where((record) {
                        final byDate = record.occurredAt.isAfter(from);
                        final byModule =
                            _moduleId == 'all' ||
                            record.recordType == _moduleId;
                        return byDate && byModule;
                      }).toList();

                      if (filtered.isEmpty) {
                        return _EmptyState(
                          icon: Icons.insights_outlined,
                          title: '분석할 데이터가 부족합니다',
                          message: '기간 또는 모듈 필터를 조정해보세요.',
                          actionLabel: '기록 허브 이동',
                          onAction: () => context.go('/records'),
                        );
                      }

                      final daily = <String, int>{};
                      for (final record in filtered) {
                        final key = DateFormat(
                          'MM/dd',
                        ).format(record.occurredAt);
                        daily.update(
                          key,
                          (value) => value + 1,
                          ifAbsent: () => 1,
                        );
                      }
                      final topModules = <String, int>{};
                      for (final record in filtered) {
                        topModules.update(
                          record.recordType,
                          (value) => value + 1,
                          ifAbsent: () => 1,
                        );
                      }
                      final sortedModules = topModules.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value));

                      return ListView(
                        padding: const EdgeInsets.all(16),
                        children: <Widget>[
                          _InfoBanner(message: '필터 결과 ${filtered.length}건'),
                          const SizedBox(height: 12),
                          _MiniBarChart(
                            values: daily.values
                                .map((e) => e.toDouble())
                                .toList(),
                            labels: daily.keys.toList(),
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          ...sortedModules.take(6).map((entry) {
                            final module = moduleById(entry.key);
                            return Card(
                              child: ListTile(
                                leading: Icon(module.icon, color: module.color),
                                title: Text(module.title),
                                trailing: Text('${entry.value}건'),
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class StatsInsightsScreen extends ConsumerWidget {
  const StatsInsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final childId = ref.watch(selectedChildIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '통계 인사이트',
      child: familyId == null || childId == null
          ? _EmptyState(
              icon: Icons.tips_and_updates_outlined,
              title: '가족/아이 선택이 필요합니다',
              message: '선택된 아이 기준으로 행동 인사이트를 계산합니다.',
              actionLabel: '아이 선택',
              onAction: () => context.go('/children'),
            )
          : FutureBuilder<List<RecordEntry>>(
              future: repo.fetchTimeline(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final timeline = snapshot.data ?? <RecordEntry>[];
                final childRecords = timeline
                    .where((record) => record.childId == childId)
                    .toList();
                if (childRecords.isEmpty) {
                  return _EmptyState(
                    icon: Icons.lightbulb_outline,
                    title: '인사이트 데이터 없음',
                    message: '선택한 아이의 기록이 필요합니다.',
                    actionLabel: '기록 추가',
                    onAction: () => context.go('/records'),
                  );
                }

                final now = DateTime.now();
                final weekStart = now.subtract(const Duration(days: 7));
                final monthStart = now.subtract(const Duration(days: 30));

                int countSince(DateTime from) => childRecords
                    .where((record) => record.occurredAt.isAfter(from))
                    .length;

                final weekCount = countSince(weekStart);
                final monthCount = countSince(monthStart);
                final activityRate = (weekCount / 7).toStringAsFixed(1);
                final consistencyScore =
                    ((weekCount == 0 ? 0 : (weekCount * 100 / (monthCount / 4)))
                            .clamp(0, 100))
                        .toStringAsFixed(0);

                final moduleCounts = <String, int>{};
                for (final record in childRecords) {
                  moduleCounts.update(
                    record.recordType,
                    (value) => value + 1,
                    ifAbsent: () => 1,
                  );
                }
                final top = moduleCounts.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value));

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: <Widget>[
                        _MetricCard(
                          icon: Icons.calendar_view_week,
                          label: '주간 기록',
                          value: '$weekCount건',
                        ),
                        _MetricCard(
                          icon: Icons.calendar_month,
                          label: '월간 기록',
                          value: '$monthCount건',
                        ),
                        _MetricCard(
                          icon: Icons.multiline_chart,
                          label: '일 평균',
                          value: '$activityRate건',
                        ),
                        _MetricCard(
                          icon: Icons.verified_outlined,
                          label: '일관성 점수',
                          value: '$consistencyScore%',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const _InfoBanner(
                      message: '일관성 점수는 최근 7일 기록 빈도를 최근 30일 패턴과 비교한 상대 지표입니다.',
                    ),
                    const SizedBox(height: 12),
                    ...top.take(5).map((entry) {
                      final module = moduleById(entry.key);
                      return Card(
                        child: ListTile(
                          leading: Icon(module.icon, color: module.color),
                          title: Text(module.title),
                          subtitle: Text(module.description),
                          trailing: Text('${entry.value}건'),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
    );
  }
}

class StatsExportScreen extends ConsumerStatefulWidget {
  const StatsExportScreen({super.key});

  @override
  ConsumerState<StatsExportScreen> createState() => _StatsExportScreenState();
}

class _StatsExportScreenState extends ConsumerState<StatsExportScreen> {
  int _days = 30;
  String _format = 'markdown';

  @override
  Widget build(BuildContext context) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final childId = ref.watch(selectedChildIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '통계 리포트 내보내기',
      child: familyId == null
          ? _EmptyState(
              icon: Icons.upload_file_outlined,
              title: '가족을 먼저 선택하세요',
              message: '선택한 가족 기록을 기반으로 통계 리포트를 생성합니다.',
              actionLabel: '가족 선택',
              onAction: () => context.go('/family'),
            )
          : Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          key: ValueKey(_days),
                          initialValue: _days,
                          decoration: const InputDecoration(
                            labelText: '기간',
                            prefixIcon: Icon(Icons.schedule),
                          ),
                          items: const <DropdownMenuItem<int>>[
                            DropdownMenuItem(value: 7, child: Text('최근 7일')),
                            DropdownMenuItem(value: 30, child: Text('최근 30일')),
                            DropdownMenuItem(value: 90, child: Text('최근 90일')),
                          ],
                          onChanged: (value) =>
                              setState(() => _days = value ?? 30),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          key: ValueKey(_format),
                          initialValue: _format,
                          decoration: const InputDecoration(
                            labelText: '포맷',
                            prefixIcon: Icon(Icons.description_outlined),
                          ),
                          items: const <DropdownMenuItem<String>>[
                            DropdownMenuItem(
                              value: 'markdown',
                              child: Text('Markdown'),
                            ),
                            DropdownMenuItem(value: 'csv', child: Text('CSV')),
                          ],
                          onChanged: (value) =>
                              setState(() => _format = value ?? 'markdown'),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: FutureBuilder<List<RecordEntry>>(
                    future: repo.fetchTimeline(familyId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final timeline = snapshot.data ?? <RecordEntry>[];
                      final from = DateTime.now().subtract(
                        Duration(days: _days),
                      );
                      var scoped = timeline
                          .where((record) => record.occurredAt.isAfter(from))
                          .toList();
                      if (childId != null) {
                        scoped = scoped
                            .where((record) => record.childId == childId)
                            .toList();
                      }

                      if (scoped.isEmpty) {
                        return _EmptyState(
                          icon: Icons.summarize_outlined,
                          title: '내보낼 통계가 없습니다',
                          message: '기간을 넓히거나 기록을 먼저 추가해 주세요.',
                          actionLabel: '기록 허브',
                          onAction: () => context.go('/records'),
                        );
                      }

                      final moduleCounts = <String, int>{};
                      for (final record in scoped) {
                        moduleCounts.update(
                          record.recordType,
                          (value) => value + 1,
                          ifAbsent: () => 1,
                        );
                      }
                      final sorted = moduleCounts.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value));

                      final output = _format == 'markdown'
                          ? _buildMarkdown(scoped, sorted, childId)
                          : _buildCsv(scoped, sorted, childId);

                      return ListView(
                        padding: const EdgeInsets.all(16),
                        children: <Widget>[
                          _InfoBanner(
                            message:
                                '범위: 최근 $_days일 · 대상 기록 ${scoped.length}건 · 포맷: ${_format.toUpperCase()}',
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              FilledButton.icon(
                                onPressed: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: output),
                                  );
                                  if (!context.mounted) {
                                    return;
                                  }
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('리포트를 클립보드에 복사했습니다.'),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.copy),
                                label: const Text('클립보드 복사'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => context.go('/stats'),
                                icon: const Icon(Icons.analytics_outlined),
                                label: const Text('통계 홈'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Theme.of(context).dividerColor,
                              ),
                            ),
                            child: SelectableText(
                              output,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(fontFamily: 'monospace'),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  String _buildMarkdown(
    List<RecordEntry> records,
    List<MapEntry<String, int>> sortedModules,
    String? childId,
  ) {
    final now = DateTime.now();
    final buffer = StringBuffer();
    buffer.writeln('# grow 통계 리포트');
    buffer.writeln();
    buffer.writeln(
      '- Generated: ${DateFormat('yyyy-MM-dd HH:mm').format(now)}',
    );
    buffer.writeln('- Range: 최근 $_days일');
    buffer.writeln('- Child Scope: ${childId ?? 'all'}');
    buffer.writeln('- Total Records: ${records.length}');
    buffer.writeln();
    buffer.writeln('## Module Distribution');
    for (final entry in sortedModules) {
      buffer.writeln('- ${moduleById(entry.key).title}: ${entry.value}건');
    }
    buffer.writeln();
    buffer.writeln('## Recent Records');
    final recent = records.toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    for (final record in recent.take(20)) {
      final module = moduleById(record.recordType);
      buffer.writeln(
        '- ${DateFormat('MM/dd HH:mm').format(record.occurredAt)} | ${module.title} | ${record.summary}',
      );
    }
    return buffer.toString();
  }

  String _buildCsv(
    List<RecordEntry> records,
    List<MapEntry<String, int>> sortedModules,
    String? childId,
  ) {
    final buffer = StringBuffer();
    buffer.writeln('section,key,value');
    buffer.writeln('meta,range_days,$_days');
    buffer.writeln('meta,child_scope,${_csv(childId ?? 'all')}');
    buffer.writeln('meta,total_records,${records.length}');
    for (final entry in sortedModules) {
      buffer.writeln(
        'module,${_csv(moduleById(entry.key).title)},${entry.value}',
      );
    }
    for (final record in records) {
      final module = moduleById(record.recordType);
      buffer.writeln(
        'record,${_csv(DateFormat('yyyy-MM-dd HH:mm').format(record.occurredAt))},${_csv('${module.title} ${record.summary}')}',
      );
    }
    return buffer.toString();
  }

  String _csv(String input) => '"${input.replaceAll('"', '""')}"';
}

class CompareChildrenScreen extends ConsumerWidget {
  const CompareChildrenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '아이 비교',
      child: familyId == null
          ? const Center(child: Text('가족을 선택해주세요.'))
          : FutureBuilder<List<ChildProfile>>(
              future: repo.fetchChildren(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final children = snapshot.data ?? <ChildProfile>[];
                if (children.length < 2) {
                  return _EmptyState(
                    icon: Icons.compare,
                    title: '비교할 아이가 부족합니다',
                    message: '2명 이상 등록 시 비교 리포트를 제공합니다.',
                    actionLabel: '아이 추가',
                    onAction: () => context.go('/children/new'),
                  );
                }

                return FutureBuilder<
                  List<({ChildProfile child, Map<String, int> summary})>
                >(
                  future: _buildComparisons(repo, children),
                  builder: (context, compareSnapshot) {
                    if (compareSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final comparisons = compareSnapshot.data ?? [];
                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: comparisons.map((entry) {
                        final top = entry.summary.entries.toList()
                          ..sort((a, b) => b.value.compareTo(a.value));
                        final topText = top
                            .take(3)
                            .map((item) {
                              return '${moduleById(item.key).title} ${item.value}건';
                            })
                            .join(', ');

                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(entry.child.name.characters.first),
                            ),
                            title: Text(entry.child.name),
                            subtitle: Text(topText.isEmpty ? '기록 없음' : topText),
                          ),
                        );
                      }).toList(),
                    );
                  },
                );
              },
            ),
    );
  }

  Future<List<({ChildProfile child, Map<String, int> summary})>>
  _buildComparisons(dynamic repo, List<ChildProfile> children) async {
    final result = <({ChildProfile child, Map<String, int> summary})>[];
    for (final child in children) {
      result.add((
        child: child,
        summary: await repo.fetchRecordSummary(child.id),
      ));
    }
    return result;
  }
}

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  Future<void> _createChannel() async {
    final familyId = ref.read(selectedFamilyIdProvider);
    if (familyId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('가족을 먼저 선택하세요.')));
      return;
    }

    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('채널 생성'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: '채널 이름',
            hintText: '예: 민준 건강기록',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('생성'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty || !mounted) {
      return;
    }

    await ref
        .read(growRepositoryProvider)
        .createChatChannel(familyId: familyId, name: name);
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '가족 채팅',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createChannel,
        icon: const Icon(Icons.add_comment),
        label: const Text('채널 생성'),
      ),
      child: familyId == null
          ? _EmptyState(
              icon: Icons.chat_bubble_outline,
              title: '가족 선택이 필요합니다',
              message: '가족별 채널로 대화를 분리해 관리합니다.',
              actionLabel: '가족 선택',
              onAction: () => context.go('/family'),
            )
          : FutureBuilder<List<ChatChannel>>(
              future: repo.fetchChatChannels(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final channels = snapshot.data ?? <ChatChannel>[];
                if (channels.isEmpty) {
                  return _EmptyState(
                    icon: Icons.forum_outlined,
                    title: '채널이 없습니다',
                    message: '가족 공지/아이별 채널을 만들어 사용하세요.',
                    actionLabel: '첫 채널 생성',
                    onAction: _createChannel,
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: channels.map((channel) {
                    final name = Uri.encodeComponent(channel.name);
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.chat),
                        title: Text(channel.name),
                        subtitle: Text(
                          '생성일 ${DateFormat('yyyy.MM.dd').format(channel.createdAt)}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            context.go('/chat/${channel.id}?name=$name'),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
    );
  }
}

class ChatRoomScreen extends ConsumerStatefulWidget {
  const ChatRoomScreen({
    super.key,
    required this.channelId,
    required this.channelName,
  });

  final String channelId;
  final String channelName;

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  final _messageController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final familyId = ref.read(selectedFamilyIdProvider);
    final text = _messageController.text.trim();
    if (familyId == null || text.isEmpty) {
      return;
    }

    setState(() => _sending = true);
    try {
      await ref
          .read(growRepositoryProvider)
          .sendChatMessage(
            familyId: familyId,
            channelId: widget.channelId,
            message: text,
          );
      if (!mounted) {
        return;
      }
      _messageController.clear();
      setState(() {});
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);
    final me = repo.currentUserId;

    return GrowScaffold(
      title: '채팅방 · ${widget.channelName}',
      actions: <Widget>[
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Chip(
            visualDensity: VisualDensity.compact,
            label: Text(repo.isSupabaseEnabled ? 'Realtime' : 'Demo Polling'),
          ),
        ),
      ],
      child: familyId == null
          ? const Center(child: Text('가족 선택이 필요합니다.'))
          : Column(
              children: <Widget>[
                Expanded(
                  child: StreamBuilder<List<ChatMessage>>(
                    stream: repo.watchChatMessagesRealtime(
                      familyId: familyId,
                      channelId: widget.channelId,
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          !snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final messages = snapshot.data ?? <ChatMessage>[];
                      if (messages.isEmpty) {
                        return const Center(child: Text('첫 메시지를 남겨보세요.'));
                      }

                      return ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.all(12),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final message = messages[messages.length - 1 - index];
                          final mine = message.senderId == me;
                          return Align(
                            alignment: mine
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 320),
                              child: Card(
                                color: mine
                                    ? Theme.of(
                                        context,
                                      ).colorScheme.primaryContainer
                                    : null,
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        message.senderName,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(message.message),
                                      const SizedBox(height: 6),
                                      Text(
                                        DateFormat(
                                          'MM/dd HH:mm',
                                        ).format(message.createdAt),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            minLines: 1,
                            maxLines: 4,
                            onSubmitted: (_) => _send(),
                            decoration: const InputDecoration(
                              hintText: '메시지 입력',
                              prefixIcon: Icon(Icons.message_outlined),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _sending ? null : _send,
                          child: Text(_sending ? '전송중' : '전송'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _recordAlert = true;
  bool _chatAlert = true;
  bool _eventAlert = true;
  bool _taskAlert = true;
  bool _nightMode = true;
  int _quietStartHour = 22;
  int _quietEndHour = 7;
  bool _loadingPrefs = false;
  bool _savingPrefs = false;
  String? _loadedFamilyId;

  Future<void> _loadPreferences(String familyId) async {
    if (_loadingPrefs) {
      return;
    }
    setState(() => _loadingPrefs = true);
    try {
      final prefs = await ref
          .read(growRepositoryProvider)
          .fetchNotificationPreferences(familyId);
      if (!mounted) {
        return;
      }
      setState(() {
        _recordAlert = prefs.recordAlert;
        _chatAlert = prefs.chatAlert;
        _eventAlert = prefs.eventAlert;
        _taskAlert = prefs.taskAlert;
        _nightMode = prefs.nightMode;
        _quietStartHour = prefs.quietStartHour;
        _quietEndHour = prefs.quietEndHour;
        _loadedFamilyId = familyId;
      });
    } finally {
      if (mounted) {
        setState(() => _loadingPrefs = false);
      }
    }
  }

  Future<void> _savePreferences() async {
    final familyId = ref.read(selectedFamilyIdProvider);
    if (familyId == null) {
      return;
    }
    if (_savingPrefs) {
      return;
    }

    setState(() => _savingPrefs = true);
    final repo = ref.read(growRepositoryProvider);
    try {
      final saved = await repo.upsertNotificationPreferences(
        NotificationPreferences(
          familyId: familyId,
          userId: repo.currentUserId ?? 'local-user',
          recordAlert: _recordAlert,
          chatAlert: _chatAlert,
          eventAlert: _eventAlert,
          taskAlert: _taskAlert,
          nightMode: _nightMode,
          quietStartHour: _quietStartHour,
          quietEndHour: _quietEndHour,
          updatedAt: DateTime.now(),
        ),
      );

      if (!mounted) {
        return;
      }
      setState(() {
        _recordAlert = saved.recordAlert;
        _chatAlert = saved.chatAlert;
        _eventAlert = saved.eventAlert;
        _taskAlert = saved.taskAlert;
        _nightMode = saved.nightMode;
        _quietStartHour = saved.quietStartHour;
        _quietEndHour = saved.quietEndHour;
        _loadedFamilyId = familyId;
      });
    } finally {
      if (mounted) {
        setState(() => _savingPrefs = false);
      }
    }
  }

  String _formatHour(int value) => '${value.toString().padLeft(2, '0')}:00';

  @override
  Widget build(BuildContext context) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);
    if (familyId != null && _loadedFamilyId != familyId && !_loadingPrefs) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadPreferences(familyId);
        }
      });
    }

    return GrowScaffold(
      title: '알림 설정',
      child: ListView(
        children: <Widget>[
          if (_loadingPrefs || _savingPrefs)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: LinearProgressIndicator(),
            ),
          ListTile(
            leading: const Icon(Icons.rule_folder_outlined),
            title: const Text('알림 규칙 고급 설정'),
            subtitle: Text(
              '야간 ${_formatHour(_quietStartHour)} ~ ${_formatHour(_quietEndHour)}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/notifications/rules'),
          ),
          ListTile(
            leading: const Icon(Icons.summarize_outlined),
            title: const Text('알림 다이제스트'),
            subtitle: const Text('최근 이벤트를 유형별로 요약합니다.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/notifications/digest'),
          ),
          const Divider(height: 1),
          SwitchListTile(
            value: _recordAlert,
            onChanged: (value) {
              setState(() => _recordAlert = value);
              _savePreferences();
            },
            title: const Text('기록 알림'),
            subtitle: const Text('수유/수면 등 기록 누락 방지'),
          ),
          SwitchListTile(
            value: _chatAlert,
            onChanged: (value) {
              setState(() => _chatAlert = value);
              _savePreferences();
            },
            title: const Text('채팅 알림'),
            subtitle: const Text('가족 채팅 새 메시지 알림'),
          ),
          SwitchListTile(
            value: _eventAlert,
            onChanged: (value) {
              setState(() => _eventAlert = value);
              _savePreferences();
            },
            title: const Text('일정 알림'),
          ),
          SwitchListTile(
            value: _taskAlert,
            onChanged: (value) {
              setState(() => _taskAlert = value);
              _savePreferences();
            },
            title: const Text('할 일 알림'),
          ),
          SwitchListTile(
            value: _nightMode,
            onChanged: (value) {
              setState(() => _nightMode = value);
              _savePreferences();
            },
            title: const Text('야간 알림 최소화'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: const Text('실시간 알림 피드'),
            subtitle: Text(
              familyId == null
                  ? '가족을 선택하면 실시간 이벤트를 표시합니다.'
                  : (repo.isSupabaseEnabled
                        ? 'Supabase Realtime 기반'
                        : 'Demo polling 기반'),
            ),
          ),
          if (familyId == null)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('현재 가족이 선택되지 않아 알림 피드가 비활성화되었습니다.'),
            )
          else
            SizedBox(
              height: 360,
              child: StreamBuilder<List<ActivityAlert>>(
                stream: repo.watchRecentAlertsRealtime(familyId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  var alerts = snapshot.data ?? <ActivityAlert>[];
                  alerts = alerts.where((alert) {
                    if (alert.type == 'record' && !_recordAlert) {
                      return false;
                    }
                    if (alert.type == 'chat' && !_chatAlert) {
                      return false;
                    }
                    if (alert.type == 'event' && !_eventAlert) {
                      return false;
                    }
                    if (alert.type == 'task' && !_taskAlert) {
                      return false;
                    }
                    return true;
                  }).toList();

                  if (alerts.isEmpty) {
                    return const Center(child: Text('표시할 알림이 없습니다.'));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    itemCount: alerts.length,
                    itemBuilder: (context, index) {
                      final alert = alerts[index];
                      final icon = alert.type == 'chat'
                          ? Icons.chat_bubble_outline
                          : Icons.fact_check_outlined;
                      return Card(
                        child: ListTile(
                          leading: Icon(icon),
                          title: Text(alert.title),
                          subtitle: Text(
                            '${alert.body}\n${DateFormat('MM/dd HH:mm').format(alert.occurredAt)}',
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class NotificationRulesScreen extends ConsumerStatefulWidget {
  const NotificationRulesScreen({super.key});

  @override
  ConsumerState<NotificationRulesScreen> createState() =>
      _NotificationRulesScreenState();
}

class _NotificationRulesScreenState
    extends ConsumerState<NotificationRulesScreen> {
  bool _loading = true;
  bool _saving = false;
  bool _recordAlert = true;
  bool _chatAlert = true;
  bool _eventAlert = true;
  bool _taskAlert = true;
  bool _nightMode = true;
  int _quietStartHour = 22;
  int _quietEndHour = 7;
  String? _loadedFamilyId;

  String _formatHour(int value) => '${value.toString().padLeft(2, '0')}:00';

  Future<void> _load(String familyId) async {
    if (_loading && _loadedFamilyId == familyId) {
      return;
    }
    setState(() {
      _loading = true;
      _loadedFamilyId = familyId;
    });
    final prefs = await ref
        .read(growRepositoryProvider)
        .fetchNotificationPreferences(familyId);
    if (!mounted) {
      return;
    }
    setState(() {
      _loading = false;
      _recordAlert = prefs.recordAlert;
      _chatAlert = prefs.chatAlert;
      _eventAlert = prefs.eventAlert;
      _taskAlert = prefs.taskAlert;
      _nightMode = prefs.nightMode;
      _quietStartHour = prefs.quietStartHour;
      _quietEndHour = prefs.quietEndHour;
    });
  }

  Future<void> _save() async {
    final familyId = ref.read(selectedFamilyIdProvider);
    if (familyId == null) {
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(growRepositoryProvider);
    await repo.upsertNotificationPreferences(
      NotificationPreferences(
        familyId: familyId,
        userId: repo.currentUserId ?? 'local-user',
        recordAlert: _recordAlert,
        chatAlert: _chatAlert,
        eventAlert: _eventAlert,
        taskAlert: _taskAlert,
        nightMode: _nightMode,
        quietStartHour: _quietStartHour,
        quietEndHour: _quietEndHour,
        updatedAt: DateTime.now(),
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('알림 규칙이 저장되었습니다.')));
  }

  @override
  Widget build(BuildContext context) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    if (familyId != null && familyId != _loadedFamilyId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _load(familyId);
        }
      });
    }

    return GrowScaffold(
      title: '알림 규칙',
      child: familyId == null
          ? const Center(child: Text('가족을 선택하면 알림 규칙을 설정할 수 있습니다.'))
          : _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '야간 시간대',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                initialValue: _quietStartHour,
                                decoration: const InputDecoration(
                                  labelText: '시작',
                                ),
                                items: List<DropdownMenuItem<int>>.generate(
                                  24,
                                  (index) => DropdownMenuItem<int>(
                                    value: index,
                                    child: Text(_formatHour(index)),
                                  ),
                                ),
                                onChanged: (value) {
                                  if (value == null) {
                                    return;
                                  }
                                  setState(() => _quietStartHour = value);
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                initialValue: _quietEndHour,
                                decoration: const InputDecoration(
                                  labelText: '종료',
                                ),
                                items: List<DropdownMenuItem<int>>.generate(
                                  24,
                                  (index) => DropdownMenuItem<int>(
                                    value: index,
                                    child: Text(_formatHour(index)),
                                  ),
                                ),
                                onChanged: (value) {
                                  if (value == null) {
                                    return;
                                  }
                                  setState(() => _quietEndHour = value);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '현재 설정: ${_formatHour(_quietStartHour)} ~ ${_formatHour(_quietEndHour)}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  value: _nightMode,
                  onChanged: (value) => setState(() => _nightMode = value),
                  title: const Text('야간 알림 최소화 사용'),
                  subtitle: const Text('야간 시간대에는 비긴급 알림 빈도를 낮춥니다.'),
                ),
                SwitchListTile(
                  value: _recordAlert,
                  onChanged: (value) => setState(() => _recordAlert = value),
                  title: const Text('기록 알림'),
                ),
                SwitchListTile(
                  value: _chatAlert,
                  onChanged: (value) => setState(() => _chatAlert = value),
                  title: const Text('채팅 알림'),
                ),
                SwitchListTile(
                  value: _eventAlert,
                  onChanged: (value) => setState(() => _eventAlert = value),
                  title: const Text('일정 알림'),
                ),
                SwitchListTile(
                  value: _taskAlert,
                  onChanged: (value) => setState(() => _taskAlert = value),
                  title: const Text('할 일 알림'),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(_saving ? '저장 중...' : '규칙 저장'),
                ),
              ],
            ),
    );
  }
}

class NotificationDigestScreen extends ConsumerWidget {
  const NotificationDigestScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    if (familyId == null) {
      return const GrowScaffold(
        title: '알림 다이제스트',
        child: Center(child: Text('가족을 선택하면 다이제스트를 확인할 수 있습니다.')),
      );
    }

    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '알림 다이제스트',
      child: FutureBuilder<List<ActivityAlert>>(
        future: repo.fetchRecentAlerts(familyId, limit: 120),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final alerts = snapshot.data ?? <ActivityAlert>[];
          final now = DateTime.now();
          final dayAgo = now.subtract(const Duration(days: 1));
          final weekAgo = now.subtract(const Duration(days: 7));
          final dayAlerts = alerts
              .where((alert) => alert.occurredAt.isAfter(dayAgo))
              .toList();
          final weekAlerts = alerts
              .where((alert) => alert.occurredAt.isAfter(weekAgo))
              .toList();

          int countType(List<ActivityAlert> source, String type) {
            return source.where((item) => item.type == type).length;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  _MetricCard(
                    icon: Icons.today_outlined,
                    label: '24시간 알림',
                    value: '${dayAlerts.length}건',
                  ),
                  _MetricCard(
                    icon: Icons.calendar_view_week_outlined,
                    label: '7일 알림',
                    value: '${weekAlerts.length}건',
                  ),
                  _MetricCard(
                    icon: Icons.chat_bubble_outline,
                    label: '채팅(7일)',
                    value: '${countType(weekAlerts, 'chat')}건',
                  ),
                  _MetricCard(
                    icon: Icons.fact_check_outlined,
                    label: '기록(7일)',
                    value: '${countType(weekAlerts, 'record')}건',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '최근 알림',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (alerts.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.info_outline),
                    title: Text('최근 알림이 없습니다.'),
                  ),
                )
              else
                ...alerts.take(20).map((alert) {
                  final icon = alert.type == 'chat'
                      ? Icons.chat_outlined
                      : Icons.notifications_active_outlined;
                  return Card(
                    child: ListTile(
                      leading: Icon(icon),
                      title: Text(alert.title),
                      subtitle: Text(
                        '${alert.body}\n${DateFormat('MM/dd HH:mm').format(alert.occurredAt)}',
                      ),
                      isThreeLine: true,
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  List<RecordEntry> _results = <RecordEntry>[];
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final familyId = ref.read(selectedFamilyIdProvider);
    if (familyId == null) {
      return;
    }
    setState(() => _loading = true);
    try {
      final results = await ref
          .read(growRepositoryProvider)
          .searchRecords(familyId: familyId, query: _controller.text);
      if (!mounted) {
        return;
      }
      setState(() => _results = results);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GrowScaffold(
      title: '통합 검색',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _controller,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              labelText: '검색어',
              hintText: '예: 체온, 38.0, 예방접종',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: _loading ? null : _search,
                icon: const Icon(Icons.send),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_loading) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          if (_results.isEmpty)
            const _InfoBanner(message: '검색 결과가 없습니다.')
          else
            ..._results.map((record) {
              final module = moduleById(record.recordType);
              return Card(
                child: ListTile(
                  leading: Icon(module.icon),
                  title: Text(module.title),
                  subtitle: Text(
                    '${record.summary}\n${_dateFormat.format(record.occurredAt)}',
                  ),
                  isThreeLine: true,
                ),
              );
            }),
        ],
      ),
    );
  }
}

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GrowScaffold(
      title: '응급 정보',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: const <Widget>[
          _EmergencyCard(
            title: '응급실 방문 체크리스트',
            body: '체온 기록, 최근 복용약, 알레르기, 보호자 연락처를 준비하세요.',
          ),
          _EmergencyCard(title: '주요 연락처', body: '119\n129(보건복지상담센터)\n지역 소아응급실'),
          _EmergencyCard(
            title: '즉시 병원 권고 증상',
            body: '고열 지속, 호흡곤란, 의식 저하, 탈수 증상',
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '프로필',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                radius: 22,
                child: Icon(Icons.person),
              ),
              title: const Text('현재 사용자'),
              subtitle: Text(repo.currentUserId ?? '로그인 정보 없음'),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.go('/family/members'),
            icon: const Icon(Icons.groups_2_outlined),
            label: const Text('가족 구성원 관리'),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () async {
              await ref.read(growRepositoryProvider).signOut();
              if (!context.mounted) {
                return;
              }
              context.go('/signin');
            },
            icon: const Icon(Icons.logout),
            label: const Text('로그아웃'),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GrowScaffold(
      title: '설정',
      child: ListView(
        children: <Widget>[
          ListTile(
            leading: const Icon(Icons.palette),
            title: const Text('테마 설정'),
            subtitle: const Text('라이트/다크/시스템'),
            onTap: () => context.go('/settings/theme'),
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('알림 설정'),
            onTap: () => context.go('/notifications'),
          ),
          ListTile(
            leading: const Icon(Icons.security),
            title: const Text('권한/보안'),
            subtitle: const Text('Supabase Auth/RLS 기반'),
            onTap: () => context.go('/settings/security'),
          ),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('데이터 백업 센터'),
            subtitle: const Text('내보내기/복구 지침'),
            onTap: () => context.go('/settings/backup'),
          ),
          ListTile(
            leading: const Icon(Icons.sync),
            title: const Text('동기화 상태'),
            subtitle: const Text('백엔드 연결/큐 상태 점검'),
            onTap: () => context.go('/settings/sync'),
          ),
          ListTile(
            leading: const Icon(Icons.speed_outlined),
            title: const Text('성능 점검'),
            onTap: () => context.go('/settings/performance'),
          ),
          ListTile(
            leading: const Icon(Icons.rule_folder_outlined),
            title: const Text('QA 상태 대시보드'),
            onTap: () => context.go('/settings/qa'),
          ),
          ListTile(
            leading: const Icon(Icons.monitor_heart_outlined),
            title: const Text('운영 리포트'),
            subtitle: const Text('자동 점검 리포트 확인'),
            onTap: () => context.go('/settings/ops-report'),
          ),
          ListTile(
            leading: const Icon(Icons.archive_outlined),
            title: const Text('운영 리포트 아카이브'),
            subtitle: const Text('주간 스냅샷 기록'),
            onTap: () => context.go('/settings/ops-archive'),
          ),
          ListTile(
            leading: const Icon(Icons.rocket_launch_outlined),
            title: const Text('출시 준비도'),
            onTap: () => context.go('/settings/release'),
          ),
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: const Text('프로필'),
            onTap: () => context.go('/profile'),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('앱 정보'),
            subtitle: const Text('grow · collaborative parenting app'),
          ),
        ],
      ),
    );
  }
}

class ThemeSettingsScreen extends ConsumerWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);

    return GrowScaffold(
      title: '테마 설정',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            '테마 모드',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SegmentedButton<ThemeMode>(
            segments: const <ButtonSegment<ThemeMode>>[
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.settings_suggest),
                label: Text('시스템'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode),
                label: Text('라이트'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode),
                label: Text('다크'),
              ),
            ],
            selected: <ThemeMode>{mode},
            onSelectionChanged: (selection) {
              if (selection.isNotEmpty) {
                ref.read(themeModeProvider.notifier).setMode(selection.first);
              }
            },
          ),
          const SizedBox(height: 12),
          const _InfoBanner(message: '앱 전역에 즉시 적용됩니다.'),
        ],
      ),
    );
  }
}

class BackupCenterScreen extends ConsumerWidget {
  const BackupCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '데이터 백업 센터',
      child: familyId == null
          ? _EmptyState(
              icon: Icons.backup_outlined,
              title: '가족 선택이 필요합니다',
              message: '선택한 가족 기준으로 기록/파일 백업을 진행합니다.',
              actionLabel: '가족 선택',
              onAction: () => context.go('/family'),
            )
          : FutureBuilder<List<RecordEntry>>(
              future: repo.fetchTimeline(familyId),
              builder: (context, snapshot) {
                final count = snapshot.data?.length ?? 0;
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    _InfoBanner(message: '백업 대상 기록: $count건'),
                    const SizedBox(height: 12),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.table_view),
                        title: const Text('CSV 내보내기'),
                        subtitle: const Text('기록을 CSV 문자열로 추출합니다.'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go('/records/export'),
                      ),
                    ),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.folder_shared),
                        title: const Text('공유 자료실 백업'),
                        subtitle: const Text('첨부파일 목록 확인 및 링크 관리'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go('/files'),
                      ),
                    ),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.history),
                        title: const Text('백업 검수 로그'),
                        subtitle: const Text(
                          'docs/quality 문서 기반 반복 검수로 백업 품질을 관리합니다.',
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class SyncStatusScreen extends ConsumerWidget {
  const SyncStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(growRepositoryProvider);
    final familyId = ref.watch(selectedFamilyIdProvider);

    return GrowScaffold(
      title: '동기화 상태',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          _InfoBanner(
            message: repo.isSupabaseEnabled
                ? 'Supabase 연결 활성화'
                : 'Demo 모드 (Supabase 미연결)',
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.cloud_done),
              title: const Text('백엔드 연결 상태'),
              subtitle: Text(
                repo.isSupabaseEnabled ? 'online' : 'offline-demo',
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('현재 사용자'),
              subtitle: Text(repo.currentUserId ?? '-'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.groups_outlined),
              title: const Text('선택 가족'),
              subtitle: Text(familyId ?? '미선택'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.tips_and_updates_outlined),
              title: const Text('권장 조치'),
              subtitle: const Text('오프라인 상태에서는 데이터 입력 후 온라인 복구 시 재동기화를 확인하세요.'),
            ),
          ),
        ],
      ),
    );
  }
}

class SecurityCenterScreen extends StatelessWidget {
  const SecurityCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GrowScaffold(
      title: '보안 점검',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const _InfoBanner(
            message: 'Supabase Auth + RLS + Storage policy 기준으로 접근이 분리됩니다.',
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              leading: Icon(Icons.verified_user_outlined),
              title: Text('인증 정책'),
              subtitle: Text('이메일/비밀번호 인증 및 세션 기반 접근 제어'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.policy_outlined),
              title: Text('RLS 정책'),
              subtitle: Text('family_members 기반으로 테이블/스토리지 접근 제한'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.shield_outlined),
              title: Text('권한 모델'),
              subtitle: Text('owner/editor/viewer 역할로 기능 차등 적용'),
            ),
          ),
          FilledButton.icon(
            onPressed: () => context.go('/profile'),
            icon: const Icon(Icons.manage_accounts),
            label: const Text('프로필/계정 관리'),
          ),
        ],
      ),
    );
  }
}

class PerformanceScreen extends ConsumerWidget {
  const PerformanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '성능 점검',
      child: familyId == null
          ? _EmptyState(
              icon: Icons.speed_outlined,
              title: '가족 선택 필요',
              message: '성능 지표는 가족 단위 데이터 기준으로 계산됩니다.',
              actionLabel: '가족 선택',
              onAction: () => context.go('/family'),
            )
          : FutureBuilder<List<RecordEntry>>(
              future: repo.fetchTimeline(familyId),
              builder: (context, timelineSnapshot) {
                final records = timelineSnapshot.data ?? <RecordEntry>[];
                return FutureBuilder<List<FamilyTask>>(
                  future: repo.fetchTasks(familyId),
                  builder: (context, taskSnapshot) {
                    final tasks = taskSnapshot.data ?? <FamilyTask>[];
                    return FutureBuilder<List<FamilyEvent>>(
                      future: repo.fetchEvents(familyId),
                      builder: (context, eventSnapshot) {
                        final events = eventSnapshot.data ?? <FamilyEvent>[];
                        return ListView(
                          padding: const EdgeInsets.all(16),
                          children: <Widget>[
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: <Widget>[
                                _MetricCard(
                                  icon: Icons.timeline,
                                  label: '기록 건수',
                                  value: '${records.length}건',
                                ),
                                _MetricCard(
                                  icon: Icons.checklist,
                                  label: '할 일',
                                  value: '${tasks.length}개',
                                ),
                                _MetricCard(
                                  icon: Icons.calendar_month,
                                  label: '일정',
                                  value: '${events.length}개',
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Card(
                              child: ListTile(
                                leading: Icon(Icons.bolt_outlined),
                                title: Text('권장 최적화'),
                                subtitle: Text(
                                  '리스트 페이지네이션, 이미지 리사이즈 업로드, 통계 캐싱 적용',
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}

class QaDashboardScreen extends ConsumerWidget {
  const QaDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routeCount = 45;
    final moduleCount = recordModules.length;

    return GrowScaffold(
      title: 'QA 상태 대시보드',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const _InfoBanner(
            message: '핵심 기준: analyze/test/format PASS + 화면/기능 목표 유지',
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.route_outlined),
              title: const Text('목표 라우트 수'),
              subtitle: Text('현재 구현 목표: $routeCount+'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.widgets_outlined),
              title: const Text('기록 모듈 수'),
              subtitle: Text('$moduleCount개'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('반복 검수 문서'),
              subtitle: const Text('docs/quality 내 1~200 반복 로그 유지'),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => context.go('/search'),
            icon: const Icon(Icons.find_in_page_outlined),
            label: const Text('통합 검색으로 회귀 점검'),
          ),
        ],
      ),
    );
  }
}

class OperationsReportScreen extends ConsumerWidget {
  const OperationsReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyId = ref.watch(selectedFamilyIdProvider);
    final repo = ref.watch(growRepositoryProvider);

    return GrowScaffold(
      title: '운영 리포트',
      child: familyId == null
          ? _EmptyState(
              icon: Icons.monitor_heart_outlined,
              title: '가족 선택 필요',
              message: '운영 리포트 지표는 가족 단위 데이터로 집계합니다.',
              actionLabel: '가족 선택',
              onAction: () => context.go('/family'),
            )
          : FutureBuilder<List<RecordEntry>>(
              future: repo.fetchTimeline(familyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final records = snapshot.data ?? <RecordEntry>[];
                final now = DateTime.now();
                final weekStart = now.subtract(const Duration(days: 7));
                final weekCount = records
                    .where((record) => record.occurredAt.isAfter(weekStart))
                    .length;
                final staleDays = records.isEmpty
                    ? '-'
                    : now
                          .difference(
                            records
                                .map((record) => record.occurredAt)
                                .reduce((a, b) => a.isAfter(b) ? a : b),
                          )
                          .inDays
                          .toString();

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    _InfoBanner(
                      message: repo.isSupabaseEnabled
                          ? '백엔드 연결: Supabase Realtime 활성'
                          : '백엔드 연결: Demo 모드',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: <Widget>[
                        _MetricCard(
                          icon: Icons.timeline,
                          label: '총 기록',
                          value: '${records.length}건',
                        ),
                        _MetricCard(
                          icon: Icons.calendar_view_week,
                          label: '최근 7일',
                          value: '$weekCount건',
                        ),
                        _MetricCard(
                          icon: Icons.update,
                          label: '최근 업데이트',
                          value: staleDays == '-' ? '-' : '$staleDays일 전',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.description_outlined),
                        title: Text('자동 점검 산출물'),
                        subtitle: Text(
                          'docs/quality/GOAL2_GATE_REPORT.md\n'
                          'docs/quality/GOAL3_GATE_REPORT.md\n'
                          'docs/quality/GOAL4_GATE_REPORT.md\n'
                          'docs/quality/GOAL5_GATE_REPORT.md\n'
                          'docs/quality/LATEST_AUDIT_SUMMARY.md\n'
                          'docs/quality/LATEST_AUDIT_SUMMARY_PHASE2.md',
                        ),
                        isThreeLine: true,
                      ),
                    ),
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.play_circle_outline),
                        title: Text('운영 점검 실행'),
                        subtitle: Text(
                          './scripts/goal2_quality_gate.sh\n'
                          './scripts/goal3_quality_gate.sh\n'
                          './scripts/goal4_quality_gate.sh\n'
                          './scripts/goal5_quality_gate.sh\n'
                          './scripts/generate_ops_report.sh\n'
                          './scripts/archive_weekly_ops_report.sh',
                        ),
                        isThreeLine: true,
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class OpsArchiveScreen extends StatelessWidget {
  const OpsArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GrowScaffold(
      title: '운영 리포트 아카이브',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const _InfoBanner(
            message: '주간 운영 리포트는 docs/quality/OPS_REPORT_ARCHIVE.md에 누적 저장됩니다.',
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              leading: Icon(Icons.file_present_outlined),
              title: Text('아카이브 파일'),
              subtitle: Text('docs/quality/OPS_REPORT_ARCHIVE.md'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.play_circle_outline),
              title: Text('생성 명령'),
              subtitle: Text(
                './scripts/goal5_quality_gate.sh\n'
                './scripts/generate_ops_report.sh\n'
                './scripts/archive_weekly_ops_report.sh',
              ),
              isThreeLine: true,
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => context.go('/settings/ops-report'),
            icon: const Icon(Icons.monitor_heart_outlined),
            label: const Text('운영 리포트 화면으로 이동'),
          ),
        ],
      ),
    );
  }
}

class ReleaseReadinessScreen extends StatefulWidget {
  const ReleaseReadinessScreen({super.key});

  @override
  State<ReleaseReadinessScreen> createState() => _ReleaseReadinessScreenState();
}

class _ReleaseReadinessScreenState extends State<ReleaseReadinessScreen> {
  bool _qaPass = true;
  bool _securityChecked = true;
  bool _backupChecked = false;
  bool _policyReviewed = false;
  bool _storeAssetsReady = false;

  @override
  Widget build(BuildContext context) {
    final items = <bool>[
      _qaPass,
      _securityChecked,
      _backupChecked,
      _policyReviewed,
      _storeAssetsReady,
    ];
    final progress = items.where((item) => item).length / items.length;

    return GrowScaffold(
      title: '출시 준비도',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          LinearProgressIndicator(value: progress),
          const SizedBox(height: 8),
          Text('완료율 ${(progress * 100).toStringAsFixed(0)}%'),
          const SizedBox(height: 12),
          CheckboxListTile(
            value: _qaPass,
            onChanged: (value) => setState(() => _qaPass = value ?? false),
            title: const Text('정적 분석/테스트 통과'),
          ),
          CheckboxListTile(
            value: _securityChecked,
            onChanged: (value) =>
                setState(() => _securityChecked = value ?? false),
            title: const Text('보안 정책 점검 완료'),
          ),
          CheckboxListTile(
            value: _backupChecked,
            onChanged: (value) =>
                setState(() => _backupChecked = value ?? false),
            title: const Text('백업/복구 절차 점검'),
          ),
          CheckboxListTile(
            value: _policyReviewed,
            onChanged: (value) =>
                setState(() => _policyReviewed = value ?? false),
            title: const Text('개인정보/약관 검토'),
          ),
          CheckboxListTile(
            value: _storeAssetsReady,
            onChanged: (value) =>
                setState(() => _storeAssetsReady = value ?? false),
            title: const Text('스토어 등록 자료 준비'),
          ),
        ],
      ),
    );
  }
}

class _FamilySelector extends StatelessWidget {
  const _FamilySelector({
    required this.families,
    required this.selectedFamilyId,
    required this.onChanged,
  });

  final List<Family> families;
  final String selectedFamilyId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      key: ValueKey(selectedFamilyId),
      initialValue: selectedFamilyId,
      decoration: const InputDecoration(
        labelText: '가족 선택',
        prefixIcon: Icon(Icons.groups),
      ),
      items: families
          .map(
            (family) => DropdownMenuItem<String>(
              value: family.id,
              child: Text(family.name),
            ),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) {
          onChanged(value);
        }
      },
    );
  }
}

class _QuickNavCard extends StatelessWidget {
  const _QuickNavCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Theme.of(
            context,
          ).colorScheme.primaryContainer.withValues(alpha: 0.45),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 28),
              const SizedBox(height: 8),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon),
              const SizedBox(height: 8),
              Text(label),
              const SizedBox(height: 6),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(
          context,
        ).colorScheme.secondaryContainer.withValues(alpha: 0.35),
      ),
      child: Text(message),
    );
  }
}

class _MiniBarChart extends StatelessWidget {
  const _MiniBarChart({
    required this.values,
    required this.labels,
    required this.color,
  });

  final List<double> values;
  final List<String> labels;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxValue = values
        .reduce((a, b) => a > b ? a : b)
        .clamp(1, double.infinity);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: SizedBox(
        height: 210,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List<Widget>.generate(values.length, (index) {
            final heightFactor = values[index] / maxValue;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      values[index].toStringAsFixed(0),
                      style: const TextStyle(fontSize: 10),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 140 * heightFactor,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[index],
                      style: const TextStyle(fontSize: 10),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 54),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}

class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(body),
          ],
        ),
      ),
    );
  }
}

double? _tryParseDouble(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is double) {
    return value;
  }
  if (value is int) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value);
  }
  return null;
}
