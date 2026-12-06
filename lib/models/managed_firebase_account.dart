class ManagedFirebaseAccount {
  const ManagedFirebaseAccount({
    required this.uid,
    required this.email,
    required this.role,
    required this.active,
  });

  final String uid;
  final String email;
  final String role;
  final bool active;

  bool get isAdmin => role == 'admin';
  String get roleLabel => switch (role) {
    'admin' => 'Administrateur',
    'seller' => 'Vendeur',
    _ => 'Client',
  };

  factory ManagedFirebaseAccount.fromMap(
    String uid,
    Map<String, dynamic> data,
  ) => ManagedFirebaseAccount(
    uid: uid,
    email: data['email'] as String? ?? '',
    role: data['role'] as String? ?? 'client',
    active: data['active'] as bool? ?? true,
  );
}
