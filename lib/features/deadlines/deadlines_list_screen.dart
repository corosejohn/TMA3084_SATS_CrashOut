import 'package:sats_app/features/booking/appointment_booking_screen.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sats_app/features/deadlines/deadline_reminder.dart';
import 'package:sats_app/features/deadlines/deadline_repository.dart';
import 'package:sats_app/core/theme/app_theme.dart';
import 'package:sats_app/features/deadlines/models/deadline_model.dart';
import 'package:sats_app/features/deadlines/set_deadline_screen.dart';

enum _DeadlineFilter { all, upcoming, overdue, dueToday }

/// FR-06-02: Deadlines List & Status Overview Screen
class DeadlinesListScreen extends StatefulWidget {
  final List<SatsDeadlineItem>? initialItems;

  const DeadlinesListScreen({super.key, this.initialItems});

  @override
  State<DeadlinesListScreen> createState() => _DeadlinesListScreenState();
}

class _DeadlinesListScreenState extends State<DeadlinesListScreen> {
  late List<SatsDeadlineItem> _items;
  _DeadlineFilter _activeFilter = _DeadlineFilter.all;

  @override
  void initState() {
    super.initState();
    _items = widget.initialItems ?? [];
    if (widget.initialItems == null) {
      _subscription = DeadlineRepository().watch().listen(
            (items) => setState(() => _items = items),
        onError: (Object e) => _showError('Could not load deadlines: $e'),
      );
    }
  }

  StreamSubscription<List<SatsDeadlineItem>>? _subscription;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _save(SatsDeadlineItem item) {
    if (widget.initialItems != null) return;
    DeadlineRepository()
        .save(item)
        .catchError((Object e) => _showError('Could not save: $e'));
  }

  int get _overdueCount => _items.where((i) => i.isOverdue).length;
  int get _upcomingCount =>
      _items.where((i) => !i.isOverdue && !i.isCompleted).length;
  int get _dueTodayCount => _items.where((i) => i.isDueToday).length;

  List<SatsDeadlineItem> get _filteredItems {
    switch (_activeFilter) {
      case _DeadlineFilter.all:
        return _items;
      case _DeadlineFilter.upcoming:
        return _items.where((i) => !i.isOverdue && !i.isCompleted).toList();
      case _DeadlineFilter.overdue:
        return _items.where((i) => i.isOverdue).toList();
      case _DeadlineFilter.dueToday:
        return _items.where((i) => i.isDueToday).toList();
    }
  }

  void _toggleFilter(_DeadlineFilter tapped) {
    setState(() {
      _activeFilter = _activeFilter == tapped ? _DeadlineFilter.all : tapped;
    });
  }

  void _replaceItem(SatsDeadlineItem updated) {
    setState(() {
      final idx = _items.indexWhere((element) => element.id == updated.id);
      if (idx != -1) {
        _items[idx] = updated;
      }
    });
    _save(updated);
  }

  Future<void> _openDetailScreen(SatsDeadlineItem item) async {
    final updated = await Navigator.push<SatsDeadlineItem>(
      context,
      MaterialPageRoute(
        builder: (_) => item.isOverdue
            ? ActionRequiredScreen(item: item)
            : DeadlineReminderScreen(item: item),
      ),
    );
    if (updated != null) {
      _replaceItem(updated);
    }
  }

  Future<void> _openOverdueAlertScreen(SatsDeadlineItem item) async {
    final updated = await Navigator.push<SatsDeadlineItem>(
      context,
      MaterialPageRoute(builder: (_) => DeadlineOverdueAlertScreen(item: item)),
    );
    if (updated != null) {
      _replaceItem(updated);
    }
  }

  Future<void> _openSetDeadline() async {
    final created = await Navigator.push<SatsDeadlineItem>(
      context,
      MaterialPageRoute(builder: (_) => const SetDeadlineScreen()),
    );
    if (created != null) {
      setState(() => _items = [..._items, created]);
      _save(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstOverdue = _items
        .where((i) => i.isOverdue)
        .cast<SatsDeadlineItem?>()
        .firstWhere((element) => element != null, orElse: () => null);

    return Scaffold(
      appBar: const SatsModuleAppBar(title: 'Deadlines'),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        onTap: (i) {
          if (i == 0) Navigator.maybePop(context);
          if (i == 2) {
            Navigator.push(context, MaterialPageRoute(
                builder: (_) => const AppointmentBookingScreen()));
          }
          if (i == 1 || i == 3) _showError('Open this from your home page');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.description_outlined), label: 'Sign-off'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), label: 'Schedule'),
          BottomNavigationBarItem(icon: Icon(Icons.paid_outlined), label: 'Treasury'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('open_set_deadline_fab'),
        backgroundColor: SatsColors.primaryAccent,
        foregroundColor: Colors.white,
        onPressed: _openSetDeadline,
        icon: const Icon(Icons.add),
        label: const Text(
          'Set Deadline',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          // Interactive Summary Counter Boxes
          Row(
            children: [
              _SummaryStatBox(
                count: '$_upcomingCount',
                label: 'Upcoming',
                countColor: const Color(0xFF7CB342),
                selected: _activeFilter == _DeadlineFilter.upcoming,
                onTap: () => _toggleFilter(_DeadlineFilter.upcoming),
              ),
              const SizedBox(width: 10),
              _SummaryStatBox(
                count: '$_overdueCount',
                label: 'Overdue',
                countColor: SatsColors.errorRed,
                selected: _activeFilter == _DeadlineFilter.overdue,
                onTap: () => _toggleFilter(_DeadlineFilter.overdue),
              ),
              const SizedBox(width: 10),
              _SummaryStatBox(
                count: '$_dueTodayCount',
                label: 'Due today',
                countColor: SatsColors.primaryAccent,
                selected: _activeFilter == _DeadlineFilter.dueToday,
                onTap: () => _toggleFilter(_DeadlineFilter.dueToday),
              ),
            ],
          ),

          if (_activeFilter != _DeadlineFilter.all) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filtered by: ${_activeFilter.name.toUpperCase()}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: SatsColors.primaryAccent,
                  ),
                ),
                GestureDetector(
                  onTap: () =>
                      setState(() => _activeFilter = _DeadlineFilter.all),
                  child: const Text(
                    'Show all',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: SatsColors.darkInk,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),

          // Overdue Alert Banner (Tapping opens FR-06-05 Deadline Alert)
          if (_overdueCount > 0)
            GestureDetector(
              onTap: firstOverdue != null
                  ? () => _openOverdueAlertScreen(firstOverdue)
                  : null,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBEAEA),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: SatsColors.errorRed,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$_overdueCount Deadline overdue',
                            style: const TextStyle(
                              color: SatsColors.errorRed,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Submissions below have passed their deadline without being submitted.',
                            style: TextStyle(
                              color: SatsColors.errorRed,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: SatsColors.errorRed,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // In-app reminders, shown while this screen is open
          for (final item in _items.where((i) => isReminderDue(
            due: i.dueDateTime,
            reminderOffset: i.reminderOffset,
            isCompleted: i.isCompleted,
            now: DateTime.now(),
          )))
            Card(
              color: const Color(0xFFEEF9D6),
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.notifications_active_outlined),
                title: Text('Reminder: ${item.title}'),
                subtitle: Text('Due ${item.formattedDateTime}'),
                onTap: () => _openDetailScreen(item),
              ),
            ),

          if (_filteredItems.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: SatsColors.borderGrey),
              ),
              child: const Center(
                child: Text(
                  'No deadlines in this category',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
              ),
            )
          else
            ..._filteredItems.map(
                  (item) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _DeadlineItemCard(
                  item: item,
                  onTap: () => _openDetailScreen(item),
                  onOpenAlertView: () => _openOverdueAlertScreen(item),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryStatBox extends StatelessWidget {
  final String count;
  final String label;
  final Color countColor;
  final bool selected;
  final VoidCallback onTap;

  const _SummaryStatBox({
    required this.count,
    required this.label,
    required this.countColor,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? countColor : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                count,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: countColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeadlineItemCard extends StatelessWidget {
  final SatsDeadlineItem item;
  final VoidCallback onTap;
  final VoidCallback onOpenAlertView;

  const _DeadlineItemCard({
    required this.item,
    required this.onTap,
    required this.onOpenAlertView,
  });

  @override
  Widget build(BuildContext context) {
    final overdue = item.isOverdue;
    final completed = item.isCompleted;

    final borderColor = overdue ? SatsColors.errorRed : SatsColors.successLime;
    final pillBg = overdue ? const Color(0xFFFBEAEA) : const Color(0xFFEEF9D6);
    final pillFg = overdue ? SatsColors.errorRed : const Color(0xFF689F38);
    final badgeText = completed
        ? '• Completed'
        : (overdue ? '• Overdue' : '• Upcoming');
    final footerStatus = completed
        ? 'Submitted ✓'
        : (overdue ? 'Overdue  →' : 'On track  →');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: SatsColors.darkInk,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: pillFg,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${item.documentType}   • Due ${item.formattedDate}'
                  '${overdue ? '   • ${item.daysOverdue} days late' : ''}',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.black,
                  child: Icon(Icons.person, color: Colors.white, size: 16),
                ),
                Row(
                  children: [
                    if (overdue)
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: onOpenAlertView,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFBEAEA),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Alert Log',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: SatsColors.errorRed,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Text(
                      footerStatus,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: pillFg,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// FR-06-03: Action Required Screen (Frame 3)
class ActionRequiredScreen extends StatefulWidget {
  final SatsDeadlineItem item;

  const ActionRequiredScreen({super.key, required this.item});

  @override
  State<ActionRequiredScreen> createState() => _ActionRequiredScreenState();
}

class _ActionRequiredScreenState extends State<ActionRequiredScreen> {
  late SatsDeadlineItem _currentItem;

  @override
  void initState() {
    super.initState();
    _currentItem = widget.item;
  }

  Future<void> _handleExtendDeadline() async {
    final updated = await Navigator.push<SatsDeadlineItem>(
      context,
      MaterialPageRoute(
        builder: (_) => SetDeadlineScreen(existingItem: _currentItem),
      ),
    );
    if (updated != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Deadline extended to ${updated.formattedDateTime}'),
        ),
      );
      Navigator.pop(context, updated);
    }
  }

  void _handleNudge() {
    setState(() {
      _currentItem = _currentItem.copyWith(isNudged: true);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Nudge sent to ${_currentItem.responsible} via FCM.'),
      ),
    );
  }

  void _handleEscalate() {
    setState(() {
      _currentItem = _currentItem.copyWith(isEscalated: true);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Flagged and escalated to President.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SatsModuleAppBar(
        title: 'Action Required',
        onBackPressed: () => Navigator.pop(context, _currentItem),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFBEAEA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: SatsColors.errorRed,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'This submission is overdue',
                        style: TextStyle(
                          color: SatsColors.errorRed,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'The deadline passed on ${_currentItem.formattedDate} and nothing was submitted.',
                        style: const TextStyle(
                          color: SatsColors.errorRed,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _MetadataCard(
            title: _currentItem.title,
            badgeText: '• Overdue',
            isOverdue: true,
            rows: {
              'Programme': _currentItem.programme,
              'Responsible': _currentItem.responsible,
              'Deadline': _currentItem.formattedDateTime,
              'Days overdue': '${_currentItem.daysOverdue} days',
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'NEXT ACTION',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          _ActionOptionCard(
            title: 'Nudge the responsible member',
            subtitle: 'Send an in-app notification and FCM push alert',
            statusTag: _currentItem.isNudged ? 'Sent ✓' : null,
            onTap: _handleNudge,
          ),
          _ActionOptionCard(
            title: 'Extend the deadline',
            subtitle: 'Grant more time (the new date applies to all related submissions)',
            onTap: _handleExtendDeadline,
          ),
          _ActionOptionCard(
            title: 'Escalate to President',
            subtitle: 'Flag as priority for executive attention.',
            statusTag: _currentItem.isEscalated ? 'Escalated ✓' : null,
            onTap: _handleEscalate,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SatsColors.primaryAccent,
                    side: const BorderSide(color: SatsColors.primaryAccent),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _handleExtendDeadline,
                  child: const Text(
                    'Extend Deadline',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SatsColors.errorRed,
                    side: const BorderSide(color: SatsColors.errorRed),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _handleEscalate,
                  child: const Text(
                    'Escalate',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// FR-06-04: Deadline Reminder Screen (Frame 4)
class DeadlineReminderScreen extends StatefulWidget {
  final SatsDeadlineItem item;

  const DeadlineReminderScreen({super.key, required this.item});

  @override
  State<DeadlineReminderScreen> createState() => _DeadlineReminderScreenState();
}

class _DeadlineReminderScreenState extends State<DeadlineReminderScreen> {
  bool _fcmPushEnabled = true;
  bool _inAppBannerEnabled = true;

  void _openSubmissionSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.item.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: SatsColors.darkInk,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${widget.item.documentType} • Responsible: ${widget.item.responsible}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SatsColors.primaryAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    final completedItem = widget.item.copyWith(
                      isCompleted: true,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Submission verified and marked done.'),
                      ),
                    );
                    Navigator.pop(context, completedItem);
                  },
                  child: const Text(
                    'Confirm & Mark Submitted',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusBadge = widget.item.isCompleted ? '• Completed' : '• Upcoming';

    return Scaffold(
      appBar: const SatsModuleAppBar(title: 'Deadline Reminder'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF9D6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.access_time, color: Color(0xFF689F38)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.isCompleted
                            ? 'Submission completed'
                            : 'Submission due soon',
                        style: const TextStyle(
                          color: Color(0xFF558B2F),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '"${widget.item.title}" is due on ${widget.item.formattedDateTime}.',
                        style: const TextStyle(
                          color: Color(0xFF558B2F),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _MetadataCard(
            title: widget.item.title,
            badgeText: statusBadge,
            isOverdue: false,
            rows: {
              'Type': widget.item.type == DeadlineType.submission
                  ? 'Submission deadline'
                  : 'Review deadline',
              'Due': widget.item.formattedDateTime,
              'Remaining': widget.item.isCompleted
                  ? '• Submitted'
                  : '• ${widget.item.daysRemaining} more days',
              'Reminder set': widget.item.reminderDisplayLabel,
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'REMINDER SETTINGS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: SatsColors.borderGrey),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SwitchListTile(
                  activeThumbColor: Colors.white,
                  activeTrackColor: SatsColors.successLime,
                  title: const Text(
                    'Push notification (FCM)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Sent even when the app is closed',
                    style: TextStyle(fontSize: 11),
                  ),
                  value: _fcmPushEnabled,
                  onChanged: (v) => setState(() => _fcmPushEnabled = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  activeThumbColor: Colors.white,
                  activeTrackColor: SatsColors.successLime,
                  title: const Text(
                    'In-app banner',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Shown on dashboard when the app opens',
                    style: TextStyle(fontSize: 11),
                  ),
                  value: _inAppBannerEnabled,
                  onChanged: (v) => setState(() => _inAppBannerEnabled = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SatsColors.primaryAccent,
                    side: const BorderSide(color: SatsColors.primaryAccent),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Reminder snoozed for 24 hours.'),
                      ),
                    );
                    Navigator.maybePop(context);
                  },
                  child: const Text(
                    'Snooze',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SatsColors.primaryAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _openSubmissionSheet,
                  child: const Text(
                    'Open Submission',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// FR-06-05: Deadline Overdue Alert Screen (Frame 5)
class DeadlineOverdueAlertScreen extends StatelessWidget {
  final SatsDeadlineItem item;

  const DeadlineOverdueAlertScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SatsModuleAppBar(title: 'Deadline Alert'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFBEAEA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.circle, color: SatsColors.errorRed, size: 16),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Deadline passed - nothing submitted',
                        style: TextStyle(
                          color: SatsColors.errorRed,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'This document is now marked overdue across all committee dashboards.',
                        style: TextStyle(
                          color: SatsColors.errorRed,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _MetadataCard(
            title: item.title,
            badgeText: '• Overdue',
            isOverdue: true,
            rows: {
              'Deadline was': item.formattedDateTime,
              'Due': '${item.daysOverdue} days',
              'Reminder set': item.reminderDisplayLabel,
              'Alert sent': '2 • 1 push, 1 in-app',
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'COLOUR-CODED STATUS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: SatsColors.borderGrey),
            ),
            child: const Column(
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.square_rounded,
                      color: Color(0xFF8BC34A),
                      size: 18,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Green - not overdue / on track',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.square_rounded,
                      color: SatsColors.errorRed,
                      size: 18,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Red - overdue',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SatsColors.primaryAccent,
                    side: const BorderSide(color: SatsColors.primaryAccent),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () {
                    final completedItem = item.copyWith(isCompleted: true);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Deadline marked done and cleared.'),
                      ),
                    );
                    Navigator.pop(context, completedItem);
                  },
                  child: const Text(
                    'Mark Done',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SatsColors.primaryAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ActionRequiredScreen(item: item),
                      ),
                    );
                  },
                  child: const Text(
                    'Review Now',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetadataCard extends StatelessWidget {
  final String title;
  final String badgeText;
  final bool isOverdue;
  final Map<String, String> rows;

  const _MetadataCard({
    required this.title,
    required this.badgeText,
    required this.isOverdue,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SatsColors.borderGrey),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: SatsColors.darkInk,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isOverdue
                      ? const Color(0xFFFBEAEA)
                      : const Color(0xFFEEF9D6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isOverdue
                        ? SatsColors.errorRed
                        : const Color(0xFF689F38),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          ...rows.entries.map(
                (e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    e.key,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    e.value,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color:
                      isOverdue &&
                          (e.key == 'Days overdue' || e.key == 'Due')
                          ? SatsColors.errorRed
                          : SatsColors.darkInk,
                    ),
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

class _ActionOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? statusTag;
  final VoidCallback onTap;

  const _ActionOptionCard({
    required this.title,
    required this.subtitle,
    this.statusTag,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: SatsColors.borderGrey),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: SatsColors.darkInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            if (statusTag != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF9D6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  statusTag!,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF689F38),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}