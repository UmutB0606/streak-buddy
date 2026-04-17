class AppUser {
  final String uid;
  final String displayName;
  final String email;
  final String? photoUrl;
  final String partnerCode;   // Arkadaşına vereceğin 6 haneli kod
  final String? partnerId;    // Eşleşince dolar

  const AppUser({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    required this.partnerCode,
    this.partnerId,
  });

  bool get hasPartner => partnerId != null && partnerId!.isNotEmpty;

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] as String,
      displayName: map['displayName'] as String? ?? 'Kullanıcı',
      email: map['email'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      partnerCode: map['partnerCode'] as String,
      partnerId: map['partnerId'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'displayName': displayName,
    'email': email,
    'photoUrl': photoUrl,
    'partnerCode': partnerCode,
    'partnerId': partnerId,
  };
}