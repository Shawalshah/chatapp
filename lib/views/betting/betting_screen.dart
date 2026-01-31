import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/betting_viewmodel.dart';
import '../widgets/event_card.dart';
import '../widgets/shimmer_loading.dart';
import 'place_bet_sheet.dart';

class BettingScreen extends StatelessWidget {
  const BettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BettingViewModel(),
      child: const _BettingScreenContent(),
    );
  }
}

class _BettingScreenContent extends StatefulWidget {
  const _BettingScreenContent();

  @override
  State<_BettingScreenContent> createState() => _BettingScreenContentState();
}

class _BettingScreenContentState extends State<_BettingScreenContent> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authViewModel = context.read<AuthViewModel>();
      final bettingViewModel = context.read<BettingViewModel>();
      if (authViewModel.user != null) {
        bettingViewModel.loadUserBets(authViewModel.user!.id);
        bettingViewModel.loadBetHistory(authViewModel.user!.id);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bettingViewModel = context.watch<BettingViewModel>();
    final authViewModel = context.watch<AuthViewModel>();

    return Scaffold(
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Bets',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ).animate().fadeIn().slideX(begin: -0.2),
                      const SizedBox(height: 16),
                      _buildStatsRow(context, authViewModel),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverTabBarDelegate(
                  TabBar(
                    controller: _tabController,
                    indicatorColor: AppTheme.primaryColor,
                    indicatorWeight: 3,
                    labelColor: AppTheme.primaryColor,
                    unselectedLabelColor: AppTheme.textGrey,
                    tabs: const [
                      Tab(text: 'Active Bets'),
                      Tab(text: 'History'),
                    ],
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            controller: _tabController,
            children: [
              // Active Bets Tab
              _buildActiveBets(context, bettingViewModel),
              
              // History Tab
              _buildBetHistory(context, bettingViewModel),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, AuthViewModel authViewModel) {
    final user = authViewModel.user;
    
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            'Total Bets',
            '${user?.totalBets ?? 0}',
            Icons.receipt_long_rounded,
            AppTheme.primaryColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            'Wins',
            '${user?.wins ?? 0}',
            Icons.emoji_events_rounded,
            AppTheme.secondaryColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            'Winnings',
            '${user?.totalWinnings ?? 0}',
            Icons.monetization_on_rounded,
            AppTheme.goldColor,
          ),
        ),
      ],
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2);
  }

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textGrey,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveBets(BuildContext context, BettingViewModel viewModel) {
    if (viewModel.isLoading) {
      return ListView.builder(
        itemCount: 3,
        itemBuilder: (_, __) => const ShimmerListTile(),
      );
    }

    if (viewModel.activeBets.isEmpty) {
      return _buildEmptyState(
        context,
        'No active bets',
        'Place a bet on an event to see it here',
        Icons.receipt_long_rounded,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: viewModel.activeBets.length,
      itemBuilder: (context, index) {
        final bet = viewModel.activeBets[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildBetCard(context, bet, isActive: true)
              .animate()
              .fadeIn(delay: Duration(milliseconds: 50 * index))
              .slideX(begin: 0.1),
        );
      },
    );
  }

  Widget _buildBetHistory(BuildContext context, BettingViewModel viewModel) {
    if (viewModel.isLoading) {
      return ListView.builder(
        itemCount: 3,
        itemBuilder: (_, __) => const ShimmerListTile(),
      );
    }

    if (viewModel.betHistory.isEmpty) {
      return _buildEmptyState(
        context,
        'No bet history',
        'Your completed bets will appear here',
        Icons.history_rounded,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: viewModel.betHistory.length,
      itemBuilder: (context, index) {
        final bet = viewModel.betHistory[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildBetCard(context, bet, isActive: false)
              .animate()
              .fadeIn(delay: Duration(milliseconds: 50 * index))
              .slideX(begin: 0.1),
        );
      },
    );
  }

  Widget _buildBetCard(BuildContext context, bet, {required bool isActive}) {
    final isWon = bet.status.name == 'won';
    final isLost = bet.status.name == 'lost';
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(12),
        border: isActive
            ? Border.all(color: AppTheme.primaryColor.withOpacity(0.3))
            : isWon
                ? Border.all(color: AppTheme.secondaryColor.withOpacity(0.3))
                : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppTheme.primaryColor.withOpacity(0.1)
                      : isWon
                          ? AppTheme.secondaryColor.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isActive ? 'PLACED' : isWon ? 'WON' : 'LOST',
                  style: TextStyle(
                    color: isActive
                        ? AppTheme.primaryColor
                        : isWon
                            ? AppTheme.secondaryColor
                            : AppTheme.textGrey,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (!isActive && !isWon && !isLost) ...[
                const SizedBox(width: 8),
                Icon(Icons.shield_rounded, size: 14, color: AppTheme.secondaryColor),
                const SizedBox(width: 4),
                Text(
                  'Credits Safe',
                  style: TextStyle(
                    color: AppTheme.secondaryColor,
                    fontSize: 10,
                  ),
                ),
              ],
              const Spacer(),
              Text(
                '${bet.rewardMultiplier}x',
                style: TextStyle(
                  color: AppTheme.goldColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            bet.eventTitle,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            bet.teamName,
            style: TextStyle(
              color: AppTheme.textGrey,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildBetInfo('Staked', '${bet.stakeAmount}', Icons.monetization_on_outlined),
              const SizedBox(width: 24),
              _buildBetInfo(
                isWon ? 'Won' : 'Potential',
                '${isWon ? bet.rewardAmount : bet.estimatedReward}',
                Icons.emoji_events_outlined,
                color: isWon ? AppTheme.secondaryColor : null,
              ),
            ],
          ),
          if (isLost) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.secondaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.shield_rounded, size: 16, color: AppTheme.secondaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your ${bet.stakeAmount} credits are safe - no loss!',
                      style: TextStyle(
                        color: AppTheme.secondaryColor,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBetInfo(String label, String value, IconData icon, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color ?? AppTheme.textGrey),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: AppTheme.textGrey,
                fontSize: 11,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, String title, String subtitle, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: Colors.grey.shade600,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) => false;
}
