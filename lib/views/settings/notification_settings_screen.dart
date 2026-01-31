import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../services/notification_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _allNotifications = true;
  bool _betResults = true;
  bool _liveEvents = true;
  bool _teamUpdates = true;
  bool _streamAlerts = true;
  bool _promotions = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _allNotifications = prefs.getBool('notif_all') ?? true;
      _betResults = prefs.getBool('notif_bet_results') ?? true;
      _liveEvents = prefs.getBool('notif_live_events') ?? true;
      _teamUpdates = prefs.getBool('notif_team_updates') ?? true;
      _streamAlerts = prefs.getBool('notif_stream_alerts') ?? true;
      _promotions = prefs.getBool('notif_promotions') ?? false;
    });
  }

  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  void _toggleAll(bool value) {
    setState(() {
      _allNotifications = value;
      _betResults = value;
      _liveEvents = value;
      _teamUpdates = value;
      _streamAlerts = value;
    });
    _savePreference('notif_all', value);
    _savePreference('notif_bet_results', value);
    _savePreference('notif_live_events', value);
    _savePreference('notif_team_updates', value);
    _savePreference('notif_stream_alerts', value);

    // Subscribe/unsubscribe from topics
    final notificationService = NotificationService();
    if (value) {
      notificationService.subscribeToTopic('all_users');
    } else {
      notificationService.unsubscribeFromTopic('all_users');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor.withOpacity(0.1),
                    AppTheme.secondaryColor.withOpacity(0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Push Notifications',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Enable to receive updates about your bets and events',
                          style: TextStyle(
                            color: AppTheme.textGrey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _allNotifications,
                    onChanged: _toggleAll,
                    activeColor: AppTheme.primaryColor,
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: 0.1),
            const SizedBox(height: 24),
            Text(
              'Notification Types',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildNotificationTile(
                    icon: Icons.emoji_events_rounded,
                    title: 'Bet Results',
                    subtitle: 'Get notified when your bets are settled',
                    value: _betResults,
                    onChanged: _allNotifications
                        ? (value) {
                            setState(() => _betResults = value);
                            _savePreference('notif_bet_results', value);
                          }
                        : null,
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildNotificationTile(
                    icon: Icons.live_tv_rounded,
                    title: 'Live Events',
                    subtitle: 'Alerts when events you bet on go live',
                    value: _liveEvents,
                    onChanged: _allNotifications
                        ? (value) {
                            setState(() => _liveEvents = value);
                            _savePreference('notif_live_events', value);
                          }
                        : null,
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildNotificationTile(
                    icon: Icons.groups_rounded,
                    title: 'Team Updates',
                    subtitle: 'News from teams you follow',
                    value: _teamUpdates,
                    onChanged: _allNotifications
                        ? (value) {
                            setState(() => _teamUpdates = value);
                            _savePreference('notif_team_updates', value);
                          }
                        : null,
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildNotificationTile(
                    icon: Icons.videocam_rounded,
                    title: 'Stream Alerts',
                    subtitle: 'When your favorite teams go live',
                    value: _streamAlerts,
                    onChanged: _allNotifications
                        ? (value) {
                            setState(() => _streamAlerts = value);
                            _savePreference('notif_stream_alerts', value);
                          }
                        : null,
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildNotificationTile(
                    icon: Icons.local_offer_rounded,
                    title: 'Promotions',
                    subtitle: 'Special offers and bonus credits',
                    value: _promotions,
                    onChanged: (value) {
                      setState(() => _promotions = value);
                      _savePreference('notif_promotions', value);
                    },
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppTheme.textGrey,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'You can also manage notifications in your device settings',
                      style: TextStyle(
                        color: AppTheme.textGrey,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 200.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppTheme.primaryColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: onChanged == null ? AppTheme.textGrey : null,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: AppTheme.textGrey,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.primaryColor,
      ),
    );
  }
}
