class ProfileResponseModel {
  final bool? success;
  final String? message;
  final ProfileData? data;

  const ProfileResponseModel({
    this.success,
    this.message,
    this.data,
  });

  factory ProfileResponseModel.fromJson(Map<String, dynamic> json) {
    return ProfileResponseModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] is Map<String, dynamic>
          ? ProfileData.fromJson(json['data'] as Map<String, dynamic>)
          : json['data'] is Map
              ? ProfileData.fromJson(
                  Map<String, dynamic>.from(json['data'] as Map),
                )
              : null,
    );
  }
}

class ProfileData {
  final ProfileMedia? avatar;
  final ProfileMedia? shopLogo;
  final String? id;
  final String? email;
  final String? language;
  final bool? ticketAlerts;
  final bool? licenseExpiryAlerts;
  final bool? inactiveAlerts;
  final bool? teenDriverAlerts;
  final bool? communityAlerts;
  final String? role;
  final bool? isEmailVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? dob;
  final String? name;
  final String? phone;

  const ProfileData({
    this.avatar,
    this.shopLogo,
    this.id,
    this.email,
    this.language,
    this.ticketAlerts,
    this.licenseExpiryAlerts,
    this.inactiveAlerts,
    this.teenDriverAlerts,
    this.communityAlerts,
    this.role,
    this.isEmailVerified,
    this.createdAt,
    this.updatedAt,
    this.dob,
    this.name,
    this.phone,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    return ProfileData(
      avatar: _parseMedia(json['avatar']),
      shopLogo: _parseMedia(json['shopLogo']),
      id: json['_id']?.toString() ?? json['id']?.toString(),
      email: json['email']?.toString(),
      language: json['language']?.toString(),
      ticketAlerts: json['ticketAlerts'] as bool?,
      licenseExpiryAlerts: json['licenseExpiryAlerts'] as bool?,
      inactiveAlerts: json['inactiveAlerts'] as bool? ?? json['lnactiveAlerts'] as bool?,
      teenDriverAlerts: json['teenDriverAlerts'] as bool?,
      communityAlerts: json['communityAlerts'] as bool?,
      role: json['role']?.toString(),
      isEmailVerified: json['isEmailVerified'] as bool?,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      dob: _parseDate(json['dob']),
      name: json['name']?.toString(),
      phone: json['phone']?.toString(),
    );
  }

  String get avatarUrl => avatar?.url ?? '';

  static ProfileMedia? _parseMedia(dynamic value) {
    if (value is Map<String, dynamic>) {
      return ProfileMedia.fromJson(value);
    }
    if (value is Map) {
      return ProfileMedia.fromJson(Map<String, dynamic>.from(value));
    }
    return null;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}

class ProfileMedia {
  final String? publicId;
  final String? url;

  const ProfileMedia({
    this.publicId,
    this.url,
  });

  factory ProfileMedia.fromJson(Map<String, dynamic> json) {
    return ProfileMedia(
      publicId: json['public_id']?.toString() ?? json['publicId']?.toString(),
      url: json['url']?.toString(),
    );
  }
}
