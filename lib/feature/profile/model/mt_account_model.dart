class MtConnectRequest {
  final String broker;
  final String accountNumber;
  final String password;
  final String server;
  final String platform;

  const MtConnectRequest({
    required this.broker,
    required this.accountNumber,
    required this.password,
    required this.server,
    required this.platform,
  });

  Map<String, dynamic> toJson() {
    return {
      'broker': broker,
      'accountNumber': accountNumber,
      'password': password,
      'server': server,
      'platform': platform,
    };
  }
}

class MtAccount {
  final String id;
  final String broker;
  final String accountNumber;
  final String server;
  final String platform;
  final String status;
  final bool? isConnected;

  const MtAccount({
    required this.id,
    required this.broker,
    required this.accountNumber,
    required this.server,
    required this.platform,
    required this.status,
    required this.isConnected,
  });

  factory MtAccount.fromJson(Map<String, dynamic> json) {
    String readString(dynamic value) => value?.toString().trim() ?? '';

    return MtAccount(
      id: readString(json['_id'] ?? json['id']),
      broker: readString(json['broker'] ?? json['brokerName']),
      accountNumber: readString(
        json['accountNumber'] ?? json['account'] ?? json['login'],
      ),
      server: readString(json['server']),
      platform: readString(json['platform'] ?? json['type']),
      status: readString(json['status'] ?? json['connectionStatus']),
      isConnected:
          json['isConnected'] is bool ? json['isConnected'] as bool : null,
    );
  }

  String get displayPlatform {
    final lower = platform.toLowerCase();
    if (lower.contains('mt4') || lower.contains('4')) return 'MetaTrader 4';
    if (lower.contains('mt5') || lower.contains('5')) return 'MetaTrader 5';
    if (platform.isEmpty) return 'MetaTrader';
    return platform.toUpperCase();
  }

  bool get connected {
    if (isConnected != null) return isConnected!;
    final lowerStatus = status.toLowerCase();
    if (lowerStatus.contains('connected') ||
        lowerStatus.contains('active') ||
        lowerStatus.contains('ok')) {
      return true;
    }
    return status.isEmpty;
  }

  String get displayBroker => broker.isEmpty ? 'Broker' : broker;

  String get displayServer => server.isEmpty ? 'Server' : server;

  String get displayAccountNumber =>
      accountNumber.isEmpty ? 'Account' : accountNumber;
}
