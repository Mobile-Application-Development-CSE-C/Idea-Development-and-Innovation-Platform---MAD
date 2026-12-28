import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

/// Experiment 4: Notification Manager using `flutter_local_notifications`.
class Exp4NotificationsScreen extends StatefulWidget {
  const Exp4NotificationsScreen({super.key});

  @override
  State<Exp4NotificationsScreen> createState() =>
      _Exp4NotificationsScreenState();
}

class _Exp4NotificationsScreenState extends State<Exp4NotificationsScreen> {
  final _service = NotificationService.instance;
  final _customTitleCtrl = TextEditingController(text: 'New Collaboration Spark');
  final _customBodyCtrl = TextEditingController(
    text: 'Check out the latest ideas waiting for feedback in IdeaSphere!',
  );

  bool _initializing = true;
  bool _initialized = false;
  bool _permissionGranted = false;
  String _statusMessage = 'Initializing Notification Manager...';
  bool _sending = false;
  String? _lastTappedPayload;

  final Set<String> _testedTypes = {};
  final List<_NotificationLogEntry> _history = [];
  StreamSubscription<String>? _tapSub;

  @override
  void initState() {
    super.initState();
    _lastTappedPayload = _service.lastPayload;
    _tapSub = _service.onNotificationTapped.listen((payload) {
      if (!mounted) return;
      setState(() => _lastTappedPayload = payload);
      _showSnack('Opened app from notification: $payload');
    });
    _initNotifications();
  }

  @override
  void dispose() {
    _tapSub?.cancel();
    _customTitleCtrl.dispose();
    _customBodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _initNotifications() async {
    setState(() => _initializing = true);
    final status = await _service.initialize();
    if (!mounted) return;
    setState(() {
      _initializing = false;
      _initialized = status.initialized;
      _permissionGranted = status.permissionGranted;
      _statusMessage = status.message;
    });
  }

  Future<void> _requestPermission() async {
    final granted = await _service.requestPermission();
    final enabled = await _service.areNotificationsEnabled();
    if (!mounted) return;
    setState(() {
      _permissionGranted = granted || enabled;
      _statusMessage = _permissionGranted
          ? 'Notification permission granted.'
          : 'Permission denied. Enable notifications in system settings.';
    });
    _showSnack(
      _permissionGranted
          ? 'Notification permission granted.'
          : 'Notification permission was not granted.',
      isError: !_permissionGranted,
    );
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError ? Icons.error_outline : Icons.check_circle_outline,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: isError ? AppTheme.dangerText : AppTheme.mintText,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  Future<void> _runSendAction({
    required String typeLabel,
    required String summaryTitle,
    required Future<void> Function() action,
  }) async {
    setState(() => _sending = true);
    try {
      await action();
      final enabled = await _service.areNotificationsEnabled();
      if (!mounted) return;
      setState(() {
        _permissionGranted = enabled;
        _initialized = _service.isInitialized;
        _statusMessage = enabled
            ? 'Plugin initialized and ready to send notifications.'
            : _statusMessage;
        _testedTypes.add(typeLabel);
        _history.insert(
          0,
          _NotificationLogEntry(
            type: typeLabel,
            title: summaryTitle,
            time: DateTime.now(),
          ),
        );
      });
      _showSnack('$typeLabel sent to notification panel.');
    } catch (e) {
      _showSnack('Could not send notification: $e', isError: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _openCustomNotificationSheet() async {
    final formKey = GlobalKey<FormState>();
    final shouldSend = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.borderSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Custom Notification Content',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.deepIndigo,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Enter a custom title and message to dispatch immediately.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _customTitleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notification Title *',
                    hintText: 'e.g. Sprint Check-in',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Title is required'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _customBodyCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Message *',
                    hintText: 'Enter your notification message...',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Message is required'
                      : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            Navigator.pop(ctx, true);
                          }
                        },
                        icon: const Icon(Icons.send_rounded, size: 17),
                        label: const Text('Send Notification'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (shouldSend == true && mounted) {
      final title = _customTitleCtrl.text.trim();
      final body = _customBodyCtrl.text.trim();
      await _runSendAction(
        typeLabel: 'Custom Notification',
        summaryTitle: title,
        action: () => _service.sendCustomNotification(
          title: title,
          message: body,
        ),
      );
    }
  }

  String _formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final second = dt.second.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute:$second $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      appBar: AppBar(
        title: const Text('Exp 4: Notification Manager'),
        actions: [
          IconButton(
            tooltip: 'Refresh status',
            onPressed: _initNotifications,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _buildHeaderCard(),
          const SizedBox(height: 16),
          _buildStatusCard(),
          const SizedBox(height: 16),
          const Text(
            'Notification Actions',
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.deepIndigo,
            ),
          ),
          const SizedBox(height: 10),
          _ActionButtonCard(
            icon: Icons.notifications_active_outlined,
            iconBg: AppTheme.softLavender,
            iconFg: AppTheme.electricViolet,
            title: 'Send Simple Notification',
            subtitle:
                'Triggers a standard high-priority alert (ID: ${NotificationService.simpleNotificationId}).',
            buttonLabel: 'Send Simple Notification',
            busy: _sending,
            onPressed: () => _runSendAction(
              typeLabel: 'Simple Notification',
              summaryTitle: 'IdeaSphere Notification',
              action: _service.sendSimpleNotification,
            ),
          ),
          const SizedBox(height: 12),
          _ActionButtonCard(
            icon: Icons.lightbulb_outline_rounded,
            iconBg: AppTheme.yellowBg,
            iconFg: AppTheme.yellowText,
            title: 'Send Idea Reminder',
            subtitle:
                'Dispatches a big-text reminder encouraging idea review (ID: ${NotificationService.reminderNotificationId}).',
            buttonLabel: 'Send Idea Reminder',
            busy: _sending,
            onPressed: () => _runSendAction(
              typeLabel: 'Idea Reminder',
              summaryTitle: '💡 Idea Reminder',
              action: _service.sendIdeaReminder,
            ),
          ),
          const SizedBox(height: 12),
          _ActionButtonCard(
            icon: Icons.edit_notifications_outlined,
            iconBg: AppTheme.mintBg,
            iconFg: AppTheme.mintText,
            title: 'Send Notification with Custom Content',
            subtitle:
                'Customize the notification title and message before displaying it.',
            buttonLabel: 'Send Notification with Custom Content',
            busy: _sending,
            onPressed: _openCustomNotificationSheet,
          ),
          const SizedBox(height: 20),
          _buildTestedTypesSection(),
          if (_history.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildHistorySection(),
          ],
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppTheme.electricViolet.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.notifications_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notification Manager',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Experiment 4 · Local Notifications',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Demonstrates Android local notifications with channel configuration, runtime permission handling, custom payloads, and tap-to-open support using flutter_local_notifications.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    final statusColor = _initializing
        ? AppTheme.yellowText
        : (_initialized && _permissionGranted
              ? AppTheme.mintText
              : AppTheme.dangerText);
    final statusBg = _initializing
        ? AppTheme.yellowBg
        : (_initialized && _permissionGranted
              ? AppTheme.mintBg
              : AppTheme.dangerBg);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Notification Status',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.deepIndigo,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _initializing
                      ? 'Checking...'
                      : (_initialized && _permissionGranted
                            ? 'Ready'
                            : 'Action Needed'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _statusMessage,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatusChip(
                label: _initialized ? 'Plugin: Initialized' : 'Plugin: Pending',
                active: _initialized,
              ),
              _StatusChip(
                label: _permissionGranted
                    ? 'Permission: Granted'
                    : 'Permission: Needed',
                active: _permissionGranted,
              ),
              const _StatusChip(
                label: 'Channel: ${NotificationService.channelId}',
                active: true,
              ),
            ],
          ),
          if (_lastTappedPayload != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.softLavender,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.touch_app_outlined,
                    size: 16,
                    color: AppTheme.electricViolet,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Last tapped payload: $_lastTappedPayload',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.deepIndigo,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (!_permissionGranted && !_initializing) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _requestPermission,
                icon: const Icon(Icons.security_rounded, size: 17),
                label: const Text('Grant Notification Permission'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTestedTypesSection() {
    const allTypes = [
      'Simple Notification',
      'Idea Reminder',
      'Custom Notification',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Notification Types Tested',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.deepIndigo,
                ),
              ),
              const Spacer(),
              Text(
                '${_testedTypes.length}/${allTypes.length}',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.electricViolet,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final type in allTypes)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _testedTypes.contains(type)
                        ? AppTheme.mintBg
                        : AppTheme.bgPage,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _testedTypes.contains(type)
                          ? AppTheme.mintText.withValues(alpha: 0.35)
                          : AppTheme.borderSoft,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _testedTypes.contains(type)
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 15,
                        color: _testedTypes.contains(type)
                            ? AppTheme.mintText
                            : AppTheme.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        type,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _testedTypes.contains(type)
                              ? AppTheme.mintText
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Dispatches',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.deepIndigo,
            ),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < _history.length && i < 6; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    size: 18,
                    color: AppTheme.electricViolet,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _history[i].title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          _history[i].type,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _formatTime(_history[i].time),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (i < _history.length - 1 && i < 5)
              const Divider(color: AppTheme.borderSoft, height: 1),
          ],
        ],
      ),
    );
  }
}

class _ActionButtonCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final bool busy;
  final VoidCallback onPressed;

  const _ActionButtonCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.busy,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: iconFg, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: busy ? null : onPressed,
            icon: const Icon(Icons.send_rounded, size: 16),
            label: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool active;

  const _StatusChip({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active ? AppTheme.softLavender : AppTheme.bgPage,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: active ? AppTheme.deepIndigo : AppTheme.textSecondary,
        ),
      ),
    );
  }
}

class _NotificationLogEntry {
  final String type;
  final String title;
  final DateTime time;

  const _NotificationLogEntry({
    required this.type,
    required this.title,
    required this.time,
  });
}
