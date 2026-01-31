import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/message_model.dart';
import '../../data/repositories/chat_repository.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/chat_viewmodel.dart';
import 'chat_screen.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authViewModel = context.read<AuthViewModel>();
      final chatViewModel = context.read<ChatViewModel>();
      if (authViewModel.user != null) {
        chatViewModel.loadUserChats(authViewModel.user!.id);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatViewModel = context.watch<ChatViewModel>();
    final authViewModel = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Messages',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_square),
            onPressed: () => _showNewChatDialog(context, authViewModel, chatViewModel),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => _searchUsers(value, authViewModel, chatViewModel),
                decoration: InputDecoration(
                  hintText: 'Search users...',
                  hintStyle: TextStyle(color: AppTheme.textGrey),
                  prefixIcon: Icon(Icons.search_rounded, color: AppTheme.textGrey),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ),

          // Search results or chat list
          Expanded(
            child: _isSearching && _searchResults.isNotEmpty
                ? _buildSearchResults(authViewModel, chatViewModel)
                : _buildChatList(chatViewModel, authViewModel),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(AuthViewModel authViewModel, ChatViewModel chatViewModel) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final user = _searchResults[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: AppTheme.primaryColor,
            backgroundImage: user['photoUrl'] != null
                ? CachedNetworkImageProvider(user['photoUrl'])
                : null,
            child: user['photoUrl'] == null
                ? Text(
                    (user['displayName'] ?? 'U')[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  )
                : null,
          ),
          title: Text(user['displayName'] ?? 'User'),
          subtitle: Text(
            user['email'] ?? '',
            style: TextStyle(color: AppTheme.textGrey, fontSize: 12),
          ),
          onTap: () => _openChat(user['id'], authViewModel, chatViewModel),
        ).animate().fadeIn(delay: Duration(milliseconds: 50 * index));
      },
    );
  }

  Widget _buildChatList(ChatViewModel chatViewModel, AuthViewModel authViewModel) {
    if (chatViewModel.chatRooms.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              size: 64,
              color: Colors.grey.shade600,
            ),
            const SizedBox(height: 16),
            Text(
              'No messages yet',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start a conversation!',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: chatViewModel.chatRooms.length,
      itemBuilder: (context, index) {
        final chatRoom = chatViewModel.chatRooms[index];
        final otherUserId = chatRoom.getOtherParticipant(authViewModel.user!.id);
        final unread = chatRoom.unreadCount[authViewModel.user!.id] ?? 0;

        return FutureBuilder<Map<String, dynamic>?>(
          future: ChatRepository().getUserInfo(otherUserId),
          builder: (context, snapshot) {
            final otherUser = snapshot.data;
            final name = otherUser?['displayName'] ?? 'User';
            final photoUrl = otherUser?['photoUrl'];

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: Stack(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppTheme.primaryColor,
                      backgroundImage: photoUrl != null
                          ? CachedNetworkImageProvider(photoUrl)
                          : null,
                      child: photoUrl == null
                          ? Text(
                              name[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    if (unread > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppTheme.accentColor,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            unread > 9 ? '9+' : '$unread',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                title: Text(
                  name,
                  style: TextStyle(
                    fontWeight: unread > 0 ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  chatRoom.lastMessage ?? 'No messages yet',
                  style: TextStyle(
                    color: unread > 0 ? Colors.white70 : AppTheme.textGrey,
                    fontWeight: unread > 0 ? FontWeight.w500 : FontWeight.normal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: chatRoom.lastMessageAt != null
                    ? Text(
                        _formatTime(chatRoom.lastMessageAt!),
                        style: TextStyle(
                          color: AppTheme.textGrey,
                          fontSize: 12,
                        ),
                      )
                    : null,
                onTap: () => _openChat(otherUserId, authViewModel, chatViewModel),
              ),
            ).animate().fadeIn(delay: Duration(milliseconds: 50 * index)).slideX(begin: 0.1);
          },
        );
      },
    );
  }

  Future<void> _searchUsers(
    String query,
    AuthViewModel authViewModel,
    ChatViewModel chatViewModel,
  ) async {
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
      });
      return;
    }

    setState(() => _isSearching = true);

    final results = await chatViewModel.searchUsers(query, authViewModel.user!.id);
    setState(() => _searchResults = results);
  }

  void _openChat(
    String otherUserId,
    AuthViewModel authViewModel,
    ChatViewModel chatViewModel,
  ) async {
    await chatViewModel.openChat(authViewModel.user!.id, otherUserId);

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
            value: chatViewModel,
            child: ChatScreen(otherUserId: otherUserId),
          ),
        ),
      );
    }

    setState(() {
      _isSearching = false;
      _searchResults = [];
      _searchController.clear();
    });
  }

  void _showNewChatDialog(
    BuildContext context,
    AuthViewModel authViewModel,
    ChatViewModel chatViewModel,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return _NewChatSheet(
            scrollController: scrollController,
            onUserSelected: (userId) {
              Navigator.pop(context);
              _openChat(userId, authViewModel, chatViewModel);
            },
            currentUserId: authViewModel.user!.id,
            chatViewModel: chatViewModel,
          );
        },
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inDays > 0) {
      return '${diff.inDays}d';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m';
    } else {
      return 'now';
    }
  }
}

class _NewChatSheet extends StatefulWidget {
  final ScrollController scrollController;
  final Function(String) onUserSelected;
  final String currentUserId;
  final ChatViewModel chatViewModel;

  const _NewChatSheet({
    required this.scrollController,
    required this.onUserSelected,
    required this.currentUserId,
    required this.chatViewModel,
  });

  @override
  State<_NewChatSheet> createState() => _NewChatSheetState();
}

class _NewChatSheetState extends State<_NewChatSheet> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey.shade600,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'New Message',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.darkSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _search,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search by name...',
                hintStyle: TextStyle(color: AppTheme.textGrey),
                prefixIcon: Icon(Icons.search_rounded, color: AppTheme.textGrey),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _results.isEmpty
                  ? Center(
                      child: Text(
                        _searchController.text.isEmpty
                            ? 'Search for users to message'
                            : 'No users found',
                        style: TextStyle(color: AppTheme.textGrey),
                      ),
                    )
                  : ListView.builder(
                      controller: widget.scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final user = _results[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primaryColor,
                            backgroundImage: user['photoUrl'] != null
                                ? CachedNetworkImageProvider(user['photoUrl'])
                                : null,
                            child: user['photoUrl'] == null
                                ? Text(
                                    (user['displayName'] ?? 'U')[0].toUpperCase(),
                                    style: const TextStyle(color: Colors.white),
                                  )
                                : null,
                          ),
                          title: Text(user['displayName'] ?? 'User'),
                          subtitle: Text(
                            user['email'] ?? '',
                            style: TextStyle(color: AppTheme.textGrey, fontSize: 12),
                          ),
                          onTap: () => widget.onUserSelected(user['id']),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Future<void> _search(String query) async {
    if (query.isEmpty) {
      setState(() => _results = []);
      return;
    }

    setState(() => _isLoading = true);

    final results = await widget.chatViewModel.searchUsers(
      query,
      widget.currentUserId,
    );

    setState(() {
      _results = results;
      _isLoading = false;
    });
  }
}
