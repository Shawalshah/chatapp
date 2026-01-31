import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/teams_viewmodel.dart';
import '../widgets/team_card.dart';
import '../widgets/shimmer_loading.dart';
import 'team_detail_screen.dart';

class TeamsScreen extends StatelessWidget {
  const TeamsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TeamsViewModel(),
      child: const _TeamsScreenContent(),
    );
  }
}

class _TeamsScreenContent extends StatefulWidget {
  const _TeamsScreenContent();

  @override
  State<_TeamsScreenContent> createState() => _TeamsScreenContentState();
}

class _TeamsScreenContentState extends State<_TeamsScreenContent> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teamsViewModel = context.watch<TeamsViewModel>();
    final authViewModel = context.watch<AuthViewModel>();
    final followedTeamIds = authViewModel.user?.followedTeams ?? [];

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
                        'Teams',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ).animate().fadeIn().slideX(begin: -0.2),
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.darkCard,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search teams...',
                            prefixIcon: const Icon(Icons.search_rounded),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                          onChanged: (value) {
                            // TODO: Implement search
                          },
                        ),
                      ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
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
                      Tab(text: 'All Teams'),
                      Tab(text: 'Leaderboard'),
                      Tab(text: 'Following'),
                    ],
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            controller: _tabController,
            children: [
              // All Teams Tab
              teamsViewModel.isLoading
                  ? ListView.builder(
                      itemCount: 5,
                      itemBuilder: (_, __) => const ShimmerListTile(),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: teamsViewModel.allTeams.length,
                      itemBuilder: (context, index) {
                        final team = teamsViewModel.allTeams[index];
                        final isFollowing = followedTeamIds.contains(team.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TeamListTile(
                            team: team,
                            isFollowing: isFollowing,
                            onTap: () => _navigateToTeamDetail(context, team.id),
                            onFollowTap: () => _toggleFollow(
                              context,
                              team.id,
                              isFollowing,
                            ),
                          ).animate().fadeIn(delay: Duration(milliseconds: 50 * index)).slideX(begin: 0.1),
                        );
                      },
                    ),

              // Leaderboard Tab
              _buildLeaderboard(context, teamsViewModel),

              // Following Tab
              _buildFollowingTab(context, teamsViewModel, followedTeamIds),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderboard(BuildContext context, TeamsViewModel viewModel) {
    if (viewModel.isLoading) {
      return ListView.builder(
        itemCount: 5,
        itemBuilder: (_, __) => const ShimmerListTile(),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: viewModel.leaderboard.length,
      itemBuilder: (context, index) {
        final team = viewModel.leaderboard[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildLeaderboardTile(context, team, index + 1)
              .animate()
              .fadeIn(delay: Duration(milliseconds: 50 * index))
              .slideX(begin: 0.1),
        );
      },
    );
  }

  Widget _buildLeaderboardTile(BuildContext context, team, int rank) {
    Color rankColor;
    IconData? rankIcon;
    
    switch (rank) {
      case 1:
        rankColor = AppTheme.goldColor;
        rankIcon = Icons.emoji_events_rounded;
        break;
      case 2:
        rankColor = Colors.grey.shade400;
        rankIcon = Icons.emoji_events_rounded;
        break;
      case 3:
        rankColor = Colors.orange.shade700;
        rankIcon = Icons.emoji_events_rounded;
        break;
      default:
        rankColor = AppTheme.textGrey;
        rankIcon = null;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(12),
        border: rank <= 3
            ? Border.all(color: rankColor.withOpacity(0.3))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: rankColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: rankIcon != null
                  ? Icon(rankIcon, color: rankColor, size: 20)
                  : Text(
                      '#$rank',
                      style: TextStyle(
                        color: rankColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: team.logoUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      team.logoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.business_rounded,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  )
                : const Icon(
                    Icons.business_rounded,
                    color: AppTheme.primaryColor,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  team.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  team.industry,
                  style: TextStyle(
                    color: AppTheme.textGrey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${team.successRate.toInt()}%',
                style: TextStyle(
                  color: AppTheme.secondaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Text(
                'Win Rate',
                style: TextStyle(
                  color: AppTheme.textGrey,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFollowingTab(BuildContext context, TeamsViewModel viewModel, List<String> followedTeamIds) {
    if (followedTeamIds.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline_rounded,
              size: 64,
              color: Colors.grey.shade600,
            ),
            const SizedBox(height: 16),
            Text(
              'No teams followed yet',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Follow teams to see them here',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    final followedTeams = viewModel.allTeams
        .where((team) => followedTeamIds.contains(team.id))
        .toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: followedTeams.length,
      itemBuilder: (context, index) {
        final team = followedTeams[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TeamListTile(
            team: team,
            isFollowing: true,
            onTap: () => _navigateToTeamDetail(context, team.id),
            onFollowTap: () => _toggleFollow(context, team.id, true),
          ).animate().fadeIn(delay: Duration(milliseconds: 50 * index)).slideX(begin: 0.1),
        );
      },
    );
  }

  void _navigateToTeamDetail(BuildContext context, String teamId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TeamDetailScreen(teamId: teamId),
      ),
    );
  }

  void _toggleFollow(BuildContext context, String teamId, bool isFollowing) {
    final authViewModel = context.read<AuthViewModel>();
    final teamsViewModel = context.read<TeamsViewModel>();
    final userId = authViewModel.user?.id;

    if (userId == null) return;

    if (isFollowing) {
      teamsViewModel.unfollowTeam(teamId, userId);
    } else {
      teamsViewModel.followTeam(teamId, userId);
    }
    authViewModel.refreshUser();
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
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return false;
  }
}
