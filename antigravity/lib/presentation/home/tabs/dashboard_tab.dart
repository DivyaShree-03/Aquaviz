import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/layout/content_frame.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptic_utils.dart';
import '../home_controller.dart';
import '../../common/async_value_widget.dart';
import '../../auth/login_controller.dart';
import '../../common/widgets/custom_card.dart';

class DashboardTab extends ConsumerWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(homeControllerProvider);
    return RefreshIndicator(
      onRefresh: () => ref.read(homeControllerProvider.notifier).refresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ContentFrame.wide(
          verticalPadding: AppTheme.spacingM,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppTheme.spacingM),
              AsyncValueWidget(
                value: summaryAsync,
                data: (summary) => _buildSummaryCards(context, ref, summary),
              ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppTheme.spacingM),
              _buildQuickActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards(
      BuildContext context, WidgetRef ref, dynamic summary) {
    final loginState = ref.watch(loginControllerProvider);
    final userName = loginState.userName ?? 'User';
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Welcome / Dynamic Analytics Header Card
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.primary,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(AppTheme.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, $userName',
                style: textTheme.titleMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: AppTheme.spacingS),
              Text(
                'Dynamic Groundwater Analytics',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppTheme.spacingS),
              ReadableText(
                child: Text(
                  'Powered by real-time data and predictive models — clear insights for every region.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
        ).animate().fadeIn().slideY(begin: -0.2, end: 0),

        const SizedBox(height: AppTheme.spacingL),

        // National Trends Header
        Text(
          'National Trends',
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ).animate().fadeIn(delay: 100.ms),
        const SizedBox(height: AppTheme.spacingM),

        _buildResponsiveGrid(
          targetHeight: 150,
          minAspectRatio: 1.0,
          maxAspectRatio: 1.65,
          children: [
            const _MetricCard(
              title: 'Total DWLR Stations',
              value: '5260',
              icon: Icons.sensors,
              color: Colors.blue,
            ),
            const _MetricCard(
              title: 'States Monitored',
              value: '5',
              icon: Icons.visibility,
              color: Colors.green,
            ),
            const _MetricCard(
              title: 'Average GW Level',
              value: '-12.5 m',
              icon: Icons.water,
              color: Colors.cyan,
            ),
            _MetricCard(
              title: 'Critical Districts',
              value: summary.criticalDistrictsCount.toString(),
              icon: Icons.warning_amber_rounded,
              color: Colors.orange,
            ),
          ],
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),

        const SizedBox(height: AppTheme.spacingL),

        // Top Critical States
        Text(
          'Top Critical States',
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ).animate().fadeIn(delay: 400.ms),
        const SizedBox(height: AppTheme.spacingM),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: summary.topCriticalStates.length,
          separatorBuilder: (context, index) {
            final state = summary.topCriticalStates[index];
            if (state.stateName == 'Tamil Nadu' ||
                state.stateName == 'Haryana') {
              return const SizedBox(height: AppTheme.spacingS);
            }
            return const SizedBox.shrink();
          },
          itemBuilder: (context, index) {
            final state = summary.topCriticalStates[index];
            // Filter strictly for Tamil Nadu and Haryana
            if (state.stateName != 'Tamil Nadu' &&
                state.stateName != 'Haryana') {
              return const SizedBox.shrink();
            }

            return CustomCard(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.criticalColor.withValues(alpha: 0.1),
                  child: Text(
                    (index + 1).toString(),
                    style: textTheme.titleSmall?.copyWith(
                      color: AppTheme.criticalColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  state.stateName,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: ReadableText(
                  child: Text(
                    '${state.criticalDistrictsCount} Critical Districts',
                    style: textTheme.bodyMedium,
                  ),
                ),
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.criticalColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${state.value} m/yr',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppTheme.criticalColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            )
                .animate()
                .fadeIn(delay: Duration(milliseconds: 500 + (index * 100)))
                .slideX(begin: 0.2, end: 0);
          },
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return _buildResponsiveGrid(
      targetHeight: 125,
      minAspectRatio: 1.15,
      maxAspectRatio: 1.85,
      children: [
        _ActionTile(
          title: 'Map View',
          icon: Icons.map,
          color: Colors.deepPurple,
          onTap: () => context.push('/map'),
        ),
        _ActionTile(
          title: 'Community',
          icon: Icons.people,
          color: Colors.orange,
          onTap: () => context.push('/community'),
        ),
        _ActionTile(
          title: 'Live Data',
          icon: Icons.insights,
          color: Colors.green,
          onTap: () => context.push('/live-data'),
        ),
        _ActionTile(
          title: 'Analytics',
          icon: Icons.analytics,
          color: Colors.blue,
          onTap: () => context.push('/analytics'),
        ),
      ],
    );
  }

  Widget _buildResponsiveGrid({
    required List<Widget> children,
    required double targetHeight,
    required double minAspectRatio,
    required double maxAspectRatio,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sizeClass = WindowSizeClass.fromWidth(
          MediaQuery.sizeOf(context).width,
        );
        final columns = sizeClass.gridColumns;
        final totalSpacing = AppTheme.spacingM * (columns - 1);
        final itemWidth = (constraints.maxWidth - totalSpacing) / columns;
        final aspectRatio =
            (itemWidth / targetHeight).clamp(minAspectRatio, maxAspectRatio);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: children.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: AppTheme.spacingM,
            mainAxisSpacing: AppTheme.spacingM,
            childAspectRatio: aspectRatio,
          ),
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return CustomCard(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                color: Colors.grey[800],
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Row(
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
                const SizedBox(width: AppTheme.spacingS),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_ActionTile> createState() => _ActionTileState();
}

class _ActionTileState extends State<_ActionTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: CustomCard(
        onTap: () {
          _controller.forward().then((_) => _controller.reverse());
          HapticUtils.lightImpact();
          widget.onTap();
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(widget.icon, size: 32, color: widget.color),
            const SizedBox(height: AppTheme.spacingS),
            Text(
              widget.title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ).animate().scale(delay: 200.ms, duration: 300.ms),
    );
  }
}
