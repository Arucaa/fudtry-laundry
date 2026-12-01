class UserProfile {
  final String name;
  final String phone;
  final String email;
  final String address;

  const UserProfile({
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
  });

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: (j['nama'] ?? '') as String,
        phone: (j['no_hp'] ?? '') as String,
        email: (j['email'] ?? '') as String,
        address: (j['alamat'] ?? '') as String,
      );

  String get firstName => name.trim().split(' ').first;

  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
