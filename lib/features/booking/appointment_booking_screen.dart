import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sats_app/features/booking/booking_repository.dart';
import 'package:sats_app/core/theme/app_theme.dart';
import 'package:sats_app/core/widget/sats_inline_calendar.dart';
import 'package:sats_app/features/booking/models/signing_slot_model.dart';

/// FR-08-01: Booking Appointment Screen
class AppointmentBookingScreen extends StatefulWidget {
  final List<SigningAppointment>? initialAppointments;

  const AppointmentBookingScreen({super.key, this.initialAppointments});

  @override
  State<AppointmentBookingScreen> createState() =>
      _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState extends State<AppointmentBookingScreen> {
  final List<String> _purposes = const [
    'Digital pre-sign sign-off',
    'Pre-print sign-off',
    'Hardcopy final signature',
    'Treasury voucher verification',
  ];

  final List<SignOffDocument> _approvedDocuments = const [
    SignOffDocument(noJilid: 'No Jilid 008', programme: 'Sakura Showcase 2026'),
    SignOffDocument(
      noJilid: 'No Jilid 007',
      programme: 'Sakura Kenyalang 2026',
    ),
    SignOffDocument(noJilid: 'No Jilid 006', programme: 'Memo Mesyuarat Agung'),
  ];

  final List<String> _dailySlots = const [
    '9.00-10.00',
    '11.00-12.00',
    '13.00-14.00',
    '15.00-17.00',
  ];

  late List<SigningAppointment> _appointments;
  SignerRole _selectedSigner = SignerRole.president;
  String _selectedPurpose = 'Digital pre-sign sign-off';
  late SignOffDocument _selectedDocument;
  DateTime _selectedDate = DateTime(2026, 11, 19);
  String? _selectedSlot = '13.00-14.00';

  @override
  void initState() {
    super.initState();
    _selectedDocument = _approvedDocuments.first;
    _appointments = List.of(widget.initialAppointments ?? []);
    if (_usesFirestore) {
      final now = DateTime.now();
      _selectedDate = DateTime(now.year, now.month, now.day);
      _subscription = BookingRepository().watch().listen(
            (items) => setState(() {
          _appointments = items;
          if (_selectedSlot != null && _isSlotBooked(_selectedSlot!)) {
            _selectedSlot = null;
          }
        }),
        onError: (Object e) => _showMessage('Could not load bookings: $e'),
      );
    }
  }

  StreamSubscription<List<SigningAppointment>>? _subscription;
  bool _isSaving = false;

  bool get _usesFirestore => widget.initialAppointments == null;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Frees the slot locally and in Firestore.
  void _release(SigningAppointment appointment) {
    setState(() {
      _appointments.removeWhere((a) => a.id == appointment.id);
    });
    if (_usesFirestore) {
      BookingRepository().cancel(appointment.id).catchError(
            (Object e) => _showMessage('Could not cancel: $e'),
      );
    }
  }

  SigningAppointment? _findBookingForSlot(String slot) {
    for (final appt in _appointments) {
      if (appt.signer == _selectedSigner &&
          SigningAppointment.isSameCalendarDay(appt.date, _selectedDate) &&
          appt.timeSlot == slot) {
        return appt;
      }
    }
    return null;
  }

  bool _isSlotBooked(String slot) {
    return SigningAppointment.hasSlotCollision(
      existing: _appointments,
      signer: _selectedSigner,
      date: _selectedDate,
      timeSlot: slot,
    );
  }

  String get _slotSectionHeader {
    const shortDays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    const shortMonths = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    final dayName = shortDays[_selectedDate.weekday - 1];
    final monthName = shortMonths[_selectedDate.month - 1];
    return 'AVAILABLE SLOTS - $dayName ${_selectedDate.day} $monthName';
  }

  void _openAppointmentDetails(SigningAppointment appointment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingConfirmationScreen(
          appointment: appointment,
          onCancelAppointment: () {
            _release(appointment);
          },
          onRescheduleAppointment: () {
            _release(appointment);
            setState(() {
              _selectedSigner = appointment.signer;
              _selectedPurpose = appointment.purpose;
              _selectedDate = appointment.date;
              _selectedSlot = null;
            });
          },
        ),
      ),
    );
  }

  Future<void> _confirmBooking() async {
    if (_isSaving) return;
    if (_selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an available time slot.')),
      );
      return;
    }

    if (_isSlotBooked(_selectedSlot!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Slot collision detected: this slot is already booked.',
          ),
        ),
      );
      setState(() => _selectedSlot = null);
      return;
    }

    final created = SigningAppointment(
      id: BookingRepository.slotId(
        _selectedSigner,
        _selectedDate,
        _selectedSlot!,
      ),
      signer: _selectedSigner,
      purpose: _selectedPurpose,
      programme: _selectedDocument.programme,
      noJilid: _selectedDocument.noJilid,
      date: _selectedDate,
      timeSlot: _selectedSlot!,
    );

    if (_usesFirestore) {
      _isSaving = true;
      try {
        await BookingRepository().book(created);
      } on SlotAlreadyBookedException {
        _showMessage('Someone else just booked this slot. Choose another.');
        return;
      } catch (e) {
        _showMessage('Booking not saved: $e');
        return;
      } finally {
        _isSaving = false;
      }
      if (!mounted) return;
      setState(() => _selectedSlot = null);
    } else {
      setState(() {
        _appointments.add(created);
        _selectedSlot = null;
      });
    }

    _openAppointmentDetails(created);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SatsModuleAppBar(title: 'Booking Appointment'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _FieldHeader(text: 'BOOK WITH'),
          const SizedBox(height: 8),

          // Segmented Pill Switch: President | Principal
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F6),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: SignerRole.values.map((role) {
                final selected = _selectedSigner == role;
                return Expanded(
                  child: GestureDetector(
                    key: Key('signer_${role.name}'),
                    onTap: () {
                      setState(() {
                        _selectedSigner = role;
                        if (_selectedSlot != null &&
                            _isSlotBooked(_selectedSlot!)) {
                          _selectedSlot = null;
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: selected
                            ? const [
                          BoxShadow(
                            color: Color(0x0D000000),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          role.shortLabel,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected
                                ? SatsColors.primaryAccent
                                : Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          // Signer Status Card (• Accepting)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: SatsColors.borderGrey),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.black,
                  child: Icon(Icons.person, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedSigner.shortLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: SatsColors.darkInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _selectedSigner.organization,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF9D6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '• Accepting',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF689F38),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Purpose Dropdown
          const _FieldHeader(text: 'PURPOSE'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: SatsColors.borderGrey),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedPurpose,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down),
                style: const TextStyle(
                  fontSize: 13,
                  color: SatsColors.darkInk,
                  fontWeight: FontWeight.w500,
                ),
                items: _purposes
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedPurpose = val);
                },
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Linked Approved Document (FR-05 No. Jilid Handoff)
          const _FieldHeader(text: 'DOCUMENT FOR SIGN-OFF (NO. JILID)'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: SatsColors.borderGrey),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<SignOffDocument>(
                value: _selectedDocument,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down),
                style: const TextStyle(
                  fontSize: 13,
                  color: SatsColors.darkInk,
                  fontWeight: FontWeight.w500,
                ),
                items: _approvedDocuments
                    .map(
                      (doc) => DropdownMenuItem(
                    value: doc,
                    child: Text(doc.dropdownLabel),
                  ),
                )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedDocument = val);
                },
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Shared Calendar with Month & Year Selectors
          const _FieldHeader(text: 'DATE'),
          const SizedBox(height: 8),
          SatsInlineCalendar(
            selectedDate: _selectedDate,
            onDateSelected: (newDate) {
              setState(() {
                _selectedDate = newDate;
                if (_selectedSlot != null && _isSlotBooked(_selectedSlot!)) {
                  _selectedSlot = null;
                }
              });
            },
          ),
          const SizedBox(height: 16),

          // Available Slots Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _FieldHeader(text: _slotSectionHeader),
              const Text(
                'Tap booked slot to manage',
                style: TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(_dailySlots.length, (index) {
              final slot = _dailySlots[index];
              final existingBooking = _findBookingForSlot(slot);
              final booked = existingBooking != null;
              final selected = _selectedSlot == slot && !booked;

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == _dailySlots.length - 1 ? 0 : 6,
                  ),
                  child: GestureDetector(
                    key: Key('slot_$index'),
                    onTap: () {
                      if (booked) {
                        _openAppointmentDetails(existingBooking);
                      } else {
                        setState(() => _selectedSlot = slot);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        color: booked
                            ? const Color(0xFFF1F2F4)
                            : selected
                            ? const Color(0xFFE0F7FA)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: booked
                              ? SatsColors.borderGrey
                              : selected
                              ? SatsColors.primaryAccent
                              : SatsColors.borderGrey,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            slot,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: booked
                                  ? Colors.grey.shade500
                                  : SatsColors.darkInk,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            booked ? 'Booked' : 'Available',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: booked
                                  ? Colors.grey.shade500
                                  : selected
                                  ? SatsColors.primaryAccent
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),

          // Bottom Action Buttons: Cancel | Confirm Booking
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
                  onPressed: () => Navigator.maybePop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  key: const Key('confirm_booking_btn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SatsColors.primaryAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _confirmBooking,
                  child: const Text(
                    'Confirm Booking',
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

/// FR-08-02: Appointment Details & Booking Confirmation Screen
class BookingConfirmationScreen extends StatelessWidget {
  final SigningAppointment appointment;
  final VoidCallback onCancelAppointment;
  final VoidCallback onRescheduleAppointment;

  const BookingConfirmationScreen({
    super.key,
    required this.appointment,
    required this.onCancelAppointment,
    required this.onRescheduleAppointment,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SatsModuleAppBar(title: 'Appointment Details'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Green Confirmation Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF9D6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check, color: Color(0xFF689F38), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Booking Confirmed',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF689F38),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'The ${appointment.signer.shortLabel} has been notified. The slot is now locked for both parties.',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF689F38),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Main Appointment Details Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: SatsColors.borderGrey),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.black,
                      child: Icon(Icons.person, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appointment.signer.shortLabel,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: SatsColors.darkInk,
                            ),
                          ),
                          Text(
                            appointment.signer.organization,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF9D6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        '• Confirmed',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF689F38),
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 22),
                _DetailRow(label: 'Date', value: appointment.fullFormattedDate),
                const Divider(height: 14),
                _DetailRow(
                  label: 'Time',
                  value: appointment.formattedTimeRange,
                ),
                const Divider(height: 14),
                _DetailRow(label: 'Purpose', value: appointment.purpose),
                const Divider(height: 14),
                _DetailRow(label: 'Booked by', value: appointment.bookedBy),
                const Divider(height: 14),
                _DetailRow(
                  label: 'Location',
                  value: appointment.signer.location,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Document for Sign-Off Card (Linked to FR-05 No. Jilid)
          const _FieldHeader(text: 'DOCUMENT FOR SIGN-OFF'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: SatsColors.borderGrey),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.description_outlined,
                  color: SatsColors.darkInk,
                  size: 26,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment.programme,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: SatsColors.darkInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${appointment.noJilid} • ready to print',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF9D6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Approved',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF689F38),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Manage Appointment Section
          const _FieldHeader(text: 'MANAGE APPOINTMENT'),
          const SizedBox(height: 8),
          _ManageActionCard(
            title: 'Reschedule',
            subtitle: 'Release the current slot and notifies the invitee',
            onTap: () {
              onRescheduleAppointment();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Previous slot released. Pick a new slot.'),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          _ManageActionCard(
            title: 'Cancel appointment',
            subtitle: 'Release the slot so it becomes bookable again.',
            onTap: () {
              onCancelAppointment();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Appointment cancelled and slot unlocked.'),
                ),
              );
            },
          ),
          const SizedBox(height: 20),

          // Bottom Action Buttons: Cancel Appt | Reschedule
          Row(
            children: [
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
                  onPressed: () {
                    onCancelAppointment();
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Appointment cancelled and slot unlocked.',
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'Cancel Appt',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 12),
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
                    onRescheduleAppointment();
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Previous slot released. Pick a new slot.',
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'Reschedule',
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

class _FieldHeader extends StatelessWidget {
  final String text;

  const _FieldHeader({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Colors.grey,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: SatsColors.darkInk,
            ),
          ),
        ],
      ),
    );
  }
}

class _ManageActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ManageActionCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: SatsColors.borderGrey),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: SatsColors.darkInk,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}