import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum SatsRole {
  president(
    'president',
    'PRESIDENT',
    'Executive Review & Sign-Off Dashboard',
    Icons.person,
  ),
  secretary(
    'secretary',
    'SECRETARY',
    'Review, Check & Booking',
    Icons.credit_card,
  ),
  treasurer(
    'treasurer',
    'TREASURER',
    'Manage & Verify Budget',
    Icons.savings,
  ),
  jpkCommittee(
    'jpk_committee',
    'JPK COMMITTEE',
    'My Submission',
    Icons.groups,
  );

  final String id;
  final String label;
  final String subtitle;
  final IconData icon;

  const SatsRole(this.id, this.label, this.subtitle, this.icon);

  static SatsRole? fromId(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final role in SatsRole.values) {
      if (role.id == raw || role.label.toLowerCase() == raw.toLowerCase()) {
        return role;
      }
    }
    return null;
  }
}

class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final SatsRole? role;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.role,
  });

  factory AppUser.fromFirestore(DocumentSnapshot<Object?> doc) {
    final raw = doc.data();
    final data = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    return AppUser(
      uid: doc.id,
      email: (data['email'] as String?) ?? '',
      displayName: (data['displayName'] as String?) ?? '',
      role: SatsRole.fromId(data['role'] as String?),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'role': role?.id,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}