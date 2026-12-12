import 'package:cloud_firestore/cloud_firestore.dart';

/// Perfil del usuario en `users/{uid}`.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.createdAt,
  });

  final String uid;
  final String displayName;
  final String email;
  final DateTime createdAt;

  String get firstName => displayName.split(' ').first;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'uid': uid,
        'displayName': displayName,
        'email': email,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory UserProfile.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};
    final Object? created = data['createdAt'];
    return UserProfile(
      uid: (data['uid'] as String?) ?? doc.id,
      displayName: (data['displayName'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
    );
  }
}
