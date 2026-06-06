part of '../app_pigeon.dart';

base class Auth {
  final String? _accessToken;
  final String? _refreshToken;
  final Map<String, dynamic> data;

  Auth._internal({
    required String? accessToken,
    required String? refreshToken,
    required this.data,
  }) : _accessToken = accessToken,
       _refreshToken = refreshToken;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;

  bool get isVerified => _accessToken != null && _refreshToken != null;

  Auth copyWith({
    String? accessToken,
    String? refreshToken,
    DateTime? accessTokenExpiresAt,
    DateTime? refreshTokenExpiresAt,
  }) {
    return Auth._internal(
      accessToken: accessToken ?? _accessToken,
      refreshToken: refreshToken ?? _refreshToken,
      data: data,
    );
  }

  factory Auth.fromMap(Map<String, dynamic> json) {
    String? readString(String key) {
      final value = json[key];
      final stringValue = value?.toString().trim() ?? '';
      return stringValue.isEmpty ? null : stringValue;
    }

    return Auth._internal(
      accessToken: readString('access_token') ?? readString('accessToken'),
      refreshToken: readString('refresh_token') ?? readString('refreshToken'),
      data: json['data'] is Map
          ? Map<String, dynamic>.from(json['data'] as Map)
          : <String, dynamic>{},
    );
  }

  static Auth? _tryFromJsonString(String source) {
    try {
      return Auth.fromMap(jsonDecode(source));
    } catch (e) {
      return null;
    }
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'access_token': _accessToken,
      'refresh_token': _refreshToken,
      'data': data,
    };
  }

  @override
  String toString() {
    return 'Auth{accessToken: ${_maskToken(_accessToken)}, refreshToken: ${_maskToken(_refreshToken)}, data: $data,}';
  }

  static String _maskToken(String? token) {
    if (token == null || token.isEmpty) return '';
    if (token.length <= 12) return '***';
    return '${token.substring(0, 6)}...${token.substring(token.length - 4)}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Auth &&
        other._accessToken == _accessToken &&
        other._refreshToken == _refreshToken &&
        other.data == data;
  }

  @override
  int get hashCode => Object.hash(_accessToken, _refreshToken, data);
}
