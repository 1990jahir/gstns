import 'dart:math';

/// Holds company-scoped API context (`X-Financial-Year`, `X-Branch-Id`) and generates
/// unique `Idempotency-Key` headers for mutating endpoints when enabled.
class ApiContextHolder {
  static final ApiContextHolder _instance = ApiContextHolder._internal();
  factory ApiContextHolder() => _instance;
  static ApiContextHolder get instance => _instance;

  ApiContextHolder._internal();

  /// Temporarily false until backend deploys `api_idempotency_keys` migration on production;
  /// toggle in one place to re-enable `Idempotency-Key` header emission across all POST calls.
  bool enableIdempotencyHeaders = false;

  String _financialYear = '2026-27';
  int? _branchId;
  final Random _random = Random();

  /// Active Financial Year formatted for `X-Financial-Year` header (e.g. `2026-27`).
  String get financialYear => _financialYear;

  /// Active Branch ID (`0` or `null` = all branches).
  int? get branchId => _branchId;

  /// Updates the active Financial Year, normalizing prefixes like `'FY 2026-27'` -> `'2026-27'`.
  void setFinancialYear(String fy) {
    final normalized = fy.replaceAll('FY ', '').trim();
    if (normalized.isNotEmpty) {
      _financialYear = normalized;
    }
  }

  /// Updates the active Branch ID.
  void setBranchId(int? id) {
    _branchId = id;
  }

  /// Resets to defaults on logout.
  void reset() {
    _financialYear = '2026-27';
    _branchId = null;
  }

  /// Generates a UUIDv4-formatted idempotency key for safe retries on POST endpoints.
  String generateIdempotencyKey() {
    String hex(int count) => List.generate(
          count,
          (_) => _random.nextInt(16).toRadixString(16),
        ).join();
    return '${hex(8)}-${hex(4)}-4${hex(3)}-${(8 + _random.nextInt(4)).toRadixString(16)}${hex(3)}-${hex(12)}';
  }

  /// Returns context headers to merge onto authenticated requests.
  Map<String, String> buildContextHeaders({bool includeIdempotency = false}) {
    return {
      'X-Financial-Year': _financialYear,
      if (_branchId != null) 'X-Branch-Id': _branchId.toString(),
      if (includeIdempotency && enableIdempotencyHeaders)
        'Idempotency-Key': generateIdempotencyKey(),
    };
  }
}
