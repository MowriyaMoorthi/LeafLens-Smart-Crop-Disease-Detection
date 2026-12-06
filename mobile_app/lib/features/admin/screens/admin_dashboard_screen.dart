import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/network/api_service.dart';
import '../../../core/widgets/app_button.dart';
import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/widgets/app_card.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool _isLoadingStats = true;
  String? _statsError;
  Map<String, dynamic>? _statsData;

  // User Management State
  bool _isLoadingUsers = false;
  String? _usersError;
  List<dynamic> _usersList = [];
  final TextEditingController _userSearchCtrl = TextEditingController();

  // Diagnosis State
  bool _isLoadingDiagnoses = false;
  String? _diagnosesError;
  List<dynamic> _diagnosesList = [];

  // Moderation State
  bool _isLoadingModeration = false;
  String? _moderationError;
  List<dynamic> _moderationPosts = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAllAdminData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _userSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAllAdminData() async {
    _fetchStats();
    _fetchUsers();
    _fetchDiagnoses();
    _fetchModeration();
  }

  Future<void> _fetchStats() async {
    setState(() {
      _isLoadingStats = true;
      _statsError = null;
    });

    try {
      final res = await ApiService.getAdminStats();
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (mounted) {
          setState(() {
            _statsData = decoded;
            _isLoadingStats = false;
          });
        }
      } else if (res.statusCode == 403) {
        if (mounted) {
          setState(() {
            _statsError = context.l10n.adminAccessOnly;
            _isLoadingStats = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _statsError = context.l10n.somethingWentWrong;
            _isLoadingStats = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _statsError = context.l10n.serverError;
          _isLoadingStats = false;
        });
      }
    }
  }

  Future<void> _fetchUsers([String? query]) async {
    setState(() {
      _isLoadingUsers = true;
      _usersError = null;
    });

    try {
      final res = await ApiService.getAdminUsers(search: query);
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (mounted) {
          setState(() {
            _usersList = decoded['users'] ?? [];
            _isLoadingUsers = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _usersError = context.l10n.somethingWentWrong;
            _isLoadingUsers = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _usersError = context.l10n.serverError;
          _isLoadingUsers = false;
        });
      }
    }
  }

  Future<void> _toggleUserStatus(String userId, bool currentStatus) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          currentStatus
              ? context.l10n.deactivateUser
              : context.l10n.activateUser,
        ),
        content: Text(context.l10n.confirmUserStatusChange),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.confirm),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      final res = await ApiService.updateUserStatus(userId, !currentStatus);
      if (res.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.userStatusUpdated)));
        _fetchUsers(_userSearchCtrl.text.trim());
        _fetchStats();
      } else {
        if (!mounted) return;
        final body = jsonDecode(res.body);
        final msg = body['detail'] ?? context.l10n.somethingWentWrong;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.somethingWentWrong)));
    }
  }

  Future<void> _fetchDiagnoses() async {
    setState(() {
      _isLoadingDiagnoses = true;
      _diagnosesError = null;
    });

    try {
      final res = await ApiService.getAdminDiagnoses();
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (mounted) {
          setState(() {
            _diagnosesList = decoded['diagnoses'] ?? [];
            _isLoadingDiagnoses = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _diagnosesError = context.l10n.somethingWentWrong;
            _isLoadingDiagnoses = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _diagnosesError = context.l10n.serverError;
          _isLoadingDiagnoses = false;
        });
      }
    }
  }

  Future<void> _fetchModeration() async {
    setState(() {
      _isLoadingModeration = true;
      _moderationError = null;
    });

    try {
      final res = await ApiService.getAdminModerationPosts();
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (mounted) {
          setState(() {
            _moderationPosts = decoded['posts'] ?? [];
            _isLoadingModeration = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _moderationError = context.l10n.somethingWentWrong;
            _isLoadingModeration = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _moderationError = context.l10n.serverError;
          _isLoadingModeration = false;
        });
      }
    }
  }

  Future<void> _deletePost(String postId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.delete),
        content: Text(context.l10n.moderationDeletePostConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      final res = await ApiService.deleteAdminModerationPost(postId);
      if (res.statusCode == 204) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.postModeratedSuccess)),
        );
        _fetchModeration();
        _fetchStats();
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.somethingWentWrong)));
    }
  }

  // --- UI Tabs ---

  Widget _buildOverviewTab() {
    if (_isLoadingStats) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_statsError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_person_outlined,
                size: 64,
                color: Colors.orange,
              ),
              const SizedBox(height: 16),
              Text(
                _statsError!,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              AppButton(label: context.l10n.retry, onPressed: _fetchStats),
            ],
          ),
        ),
      );
    }

    final stats = _statsData!;
    final health = stats['system_health'] ?? {};
    final diseaseBreakdown = stats['disease_breakdown'] as List? ?? [];
    final recentAct = stats['recent_activity'] as List? ?? [];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Metric Cards Grid
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: [
            _buildMetricCard(
              context.l10n.totalUsers,
              '${stats['total_users'] ?? 0}',
              Icons.people_alt_rounded,
              Colors.blue,
              subtitle:
                  '${stats['active_users'] ?? 0} ${context.l10n.activeUsers}',
            ),
            _buildMetricCard(
              context.l10n.totalFarms,
              '${stats['total_farms'] ?? 0}',
              Icons.agriculture_rounded,
              Colors.green,
            ),
            _buildMetricCard(
              context.l10n.totalDiagnoses,
              '${stats['total_diagnoses'] ?? 0}',
              Icons.document_scanner_rounded,
              Colors.orange,
            ),
            _buildMetricCard(
              context.l10n.totalForumPosts,
              '${stats['total_forum_posts'] ?? 0}',
              Icons.forum_rounded,
              Colors.purple,
            ),
          ],
        ),
        const SizedBox(height: 18),

        // System Health Status Card
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.health_and_safety_outlined,
                    color: Colors.teal,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context.l10n.systemHealth,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(context.l10n.serverStatus),
                  Chip(
                    label: Text(
                      health['status'] == 'healthy' ? 'HEALTHY' : 'DEGRADED',
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                    backgroundColor: health['status'] == 'healthy'
                        ? Colors.green
                        : Colors.red,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(context.l10n.databaseStatus),
                  Text(
                    '${health['database'] ?? 'Unknown'}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(context.l10n.uptime),
                  Text('${health['uptime_seconds'] ?? 0}s'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Disease Breakdown
        if (diseaseBreakdown.isNotEmpty) ...[
          Text(
            context.l10n.diseaseDistribution,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              children: diseaseBreakdown.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item['disease'] ?? 'Unknown',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${item['count']}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],

        // Recent Diagnoses Activity
        if (recentAct.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            context.l10n.recentDiagnoses,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              children: recentAct.map((act) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.biotech_outlined,
                    color: Colors.green,
                  ),
                  title: Text(act['title'] ?? ''),
                  subtitle: Text(
                    'Severity: ${act['severity']} • Confidence: ${((act['confidence'] ?? 0) * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(fontSize: 12),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMetricCard(
    String label,
    String value,
    IconData icon,
    Color color, {
    String? subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUsersTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _userSearchCtrl,
            decoration: InputDecoration(
              hintText: context.l10n.searchUsersHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _userSearchCtrl.clear();
                  _fetchUsers();
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onSubmitted: (val) => _fetchUsers(val.trim()),
          ),
        ),
        Expanded(
          child: _isLoadingUsers
              ? const Center(child: CircularProgressIndicator())
              : _usersError != null
              ? Center(child: Text(_usersError!))
              : _usersList.isEmpty
              ? Center(child: Text(context.l10n.noUsersFound))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _usersList.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (ctx, idx) {
                    final u = _usersList[idx];
                    final isActive = u['is_active'] ?? true;
                    final role = u['role'] ?? 'farmer';

                    return AppCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: role == 'admin'
                              ? Colors.deepPurple
                              : Colors.green,
                          child: Icon(
                            role == 'admin' ? Icons.security : Icons.person,
                            color: Colors.white,
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                u['name'] ?? 'User',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: role == 'admin'
                                    ? Colors.deepPurple.shade100
                                    : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                role.toString().toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: role == 'admin'
                                      ? Colors.deepPurple
                                      : Colors.black54,
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              u['email'] ?? u['phone_number'] ?? 'No contact',
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  isActive ? Icons.check_circle : Icons.cancel,
                                  size: 14,
                                  color: isActive ? Colors.green : Colors.red,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isActive ? 'Active' : 'Deactivated',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isActive ? Colors.green : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: role == 'admin'
                            ? null
                            : IconButton(
                                icon: Icon(
                                  isActive
                                      ? Icons.block_outlined
                                      : Icons.check_circle_outline,
                                  color: isActive ? Colors.red : Colors.green,
                                ),
                                tooltip: isActive
                                    ? context.l10n.deactivateUser
                                    : context.l10n.activateUser,
                                onPressed: () =>
                                    _toggleUserStatus(u['id'], isActive),
                              ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildDiagnosesTab() {
    if (_isLoadingDiagnoses) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_diagnosesError != null) {
      return Center(child: Text(_diagnosesError!));
    }
    if (_diagnosesList.isEmpty) {
      return Center(child: Text(context.l10n.noDiagnosesFound));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _diagnosesList.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (ctx, idx) {
        final d = _diagnosesList[idx];
        final conf = ((d['confidence'] ?? 0) * 100).toStringAsFixed(1);
        final severity = d['severity'] ?? 'Unknown';

        return AppCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.coronavirus_outlined,
                color: Colors.green,
              ),
            ),
            title: Text(
              d['disease'] ?? 'Unknown Disease',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Confidence: $conf% • Severity: $severity'),
                if (d['created_at'] != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Detected on: ${d['created_at'].toString().split('T').first}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModerationTab() {
    if (_isLoadingModeration) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_moderationError != null) {
      return Center(child: Text(_moderationError!));
    }
    if (_moderationPosts.isEmpty) {
      return Center(child: Text(context.l10n.noModerationPosts));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _moderationPosts.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (ctx, idx) {
        final p = _moderationPosts[idx];

        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      p['title'] ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _deletePost(p['id']),
                  ),
                ],
              ),
              Text(
                'Author: ${p['author_name'] ?? 'Farmer'} • Category: ${p['crop_category'] ?? 'General'}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(
                p['description'] ?? '',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _logout() async {
    await TokenStorage.clearToken();
    if (!mounted) return;
    await AppNavigator.replaceNamed(context, AppRoutes.login);
  }

  Future<void> _showLogoutDialog() async {
    final l10n = context.l10n;
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.logout),
          content: Text(l10n.logoutConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.logout),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && mounted) {
      await _logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    const adminHeaderColor = Color(0xFF246B45);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: adminHeaderColor,
        foregroundColor: Colors.white,
        title: Text(
          context.l10n.adminDashboard,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: context.l10n.logout,
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            onPressed: _showLogoutDialog,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(68),
          child: Container(
            color: adminHeaderColor,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              labelColor: adminHeaderColor,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
              overlayColor: WidgetStateProperty.all(Colors.transparent),
              dividerColor: Colors.transparent,
              padding: EdgeInsets.zero,
              labelPadding: const EdgeInsets.symmetric(horizontal: 14),
              tabs: [
                Tab(
                  icon: const Icon(Icons.dashboard_outlined, size: 20),
                  text: context.l10n.adminOverview,
                  iconMargin: const EdgeInsets.only(bottom: 4),
                ),
                Tab(
                  icon: const Icon(Icons.people_outline, size: 20),
                  text: context.l10n.userManagement,
                  iconMargin: const EdgeInsets.only(bottom: 4),
                ),
                Tab(
                  icon: const Icon(Icons.analytics_outlined, size: 20),
                  text: context.l10n.diseaseMonitoring,
                  iconMargin: const EdgeInsets.only(bottom: 4),
                ),
                Tab(
                  icon: const Icon(Icons.shield_outlined, size: 20),
                  text: context.l10n.communityModeration,
                  iconMargin: const EdgeInsets.only(bottom: 4),
                ),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildUsersTab(),
          _buildDiagnosesTab(),
          _buildModerationTab(),
        ],
      ),
    );
  }
}
