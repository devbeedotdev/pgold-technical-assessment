class UserWallet {
  final String name;
  final double walletBalance;
  final int kycLevel;

  const UserWallet({
    required this.name,
    required this.walletBalance,
    required this.kycLevel,
  });

  factory UserWallet.fromJson(Map<String, dynamic> json) {
    return UserWallet(
      name: json['name'] as String,
      walletBalance: (json['walletBalance'] as num).toDouble(),
      kycLevel: json['kycLevel'] as int,
    );
  }
}
