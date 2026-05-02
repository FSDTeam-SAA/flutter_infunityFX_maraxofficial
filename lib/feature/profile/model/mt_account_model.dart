class MtConnectRequest {
  final String broker;
  final String accountName;
  final String login;
  final String password;
  final String server;
  final String platform;

  const MtConnectRequest({
    required this.broker,
    required this.accountName,
    required this.login,
    required this.password,
    required this.server,
    required this.platform,
  });

  Map<String, dynamic> toJson() {
    return {
      'broker': broker,
      'accountName': accountName,
      'login': login,
      'accountNumber': login,
      'password': password,
      'server': server,
      'platform': platform,
    };
  }
}

class MtAccount {
  final String id;
  final String broker;
  final String accountName;
  final String accountNumber;
  final String server;
  final String platform;
  final String status;
  final bool? isConnected;

  const MtAccount({
    required this.id,
    required this.broker,
    required this.accountName,
    required this.accountNumber,
    required this.server,
    required this.platform,
    required this.status,
    required this.isConnected,
  });

  factory MtAccount.fromJson(Map<String, dynamic> json) {
    return MtAccount(
      id: _readString(json['_id'] ?? json['id']),
      broker: _readString(json['broker'] ?? json['brokerName']),
      accountName: _readString(json['accountName'] ?? json['name']),
      accountNumber: _readString(
        json['accountNumber'] ?? json['account'] ?? json['login'],
      ),
      server: _readString(json['server']),
      platform: _readString(json['platform'] ?? json['type']),
      status: _readString(json['status'] ?? json['connectionStatus']),
      isConnected: json['isConnected'] is bool
          ? json['isConnected'] as bool
          : null,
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

  String get displayAccountName =>
      accountName.isEmpty ? displayAccountNumber : accountName;

  String get displayServer => server.isEmpty ? 'Server' : server;

  String get displayAccountNumber =>
      accountNumber.isEmpty ? 'Account' : accountNumber;
}

class MtAccountSummary {
  final MtAccount account;
  final double balance;
  final double equity;
  final double leverage;
  final String currency;
  final int positionsCount;
  final int ordersCount;
  final DateTime? lastSyncAt;

  const MtAccountSummary({
    required this.account,
    required this.balance,
    required this.equity,
    required this.leverage,
    required this.currency,
    required this.positionsCount,
    required this.ordersCount,
    required this.lastSyncAt,
  });

  factory MtAccountSummary.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> payload = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final Map<String, dynamic> accountPayload = payload['account'] is Map
        ? Map<String, dynamic>.from(payload['account'] as Map)
        : <String, dynamic>{};
    final Map<String, dynamic> summaryPayload = payload['summary'] is Map
        ? Map<String, dynamic>.from(payload['summary'] as Map)
        : <String, dynamic>{};
    final Map<String, dynamic> infoPayload =
        summaryPayload['accountInformation'] is Map
        ? Map<String, dynamic>.from(summaryPayload['accountInformation'] as Map)
        : <String, dynamic>{};

    final positions = summaryPayload['positions'];
    final orders = summaryPayload['orders'];

    return MtAccountSummary(
      account: MtAccount.fromJson(
        accountPayload.isNotEmpty ? accountPayload : payload,
      ),
      balance: _readDouble(infoPayload['balance'] ?? accountPayload['balance']),
      equity: _readDouble(infoPayload['equity'] ?? accountPayload['equity']),
      leverage: _readDouble(
        infoPayload['leverage'] ?? accountPayload['leverage'],
      ),
      currency: _readString(
        infoPayload['currency'] ?? accountPayload['currency'],
      ),
      positionsCount: _readInt(
        summaryPayload['positionsCount'] ??
            (positions is List
                ? positions.length
                : accountPayload['openPositions']),
      ),
      ordersCount: _readInt(
        summaryPayload['ordersCount'] ?? (orders is List ? orders.length : 0),
      ),
      lastSyncAt: _readDateTime(accountPayload['lastSyncAt']),
    );
  }

  String get displayCurrency => currency.isEmpty ? 'USD' : currency;
}

String _readString(dynamic value) => value?.toString().trim() ?? '';

double _readDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(_readString(value)) ?? 0;
}

int _readInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse(_readString(value)) ?? 0;
}

DateTime? _readDateTime(dynamic value) {
  final raw = _readString(value);
  if (raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}
