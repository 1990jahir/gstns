/// Strongly-typed models matching Apidog Schema `[19455328] Context` (`GET /api/v1/me/context`).
class ContextUser {
  final int id;
  final String name;
  final String email;
  final String? mobile;
  final bool isOwner;

  const ContextUser({
    required this.id,
    required this.name,
    required this.email,
    this.mobile,
    required this.isOwner,
  });

  factory ContextUser.fromJson(Map<String, dynamic> json) {
    return ContextUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobile: json['mobile']?.toString(),
      isOwner: json['is_owner'] == true,
    );
  }
}

class ContextCompany {
  final int id;
  final String? name;
  final String? gstin;
  final String? pan;
  final String? state;
  final String? stateCode;
  final bool eInvoiceEnabled;
  final bool eWayBillEnabled;

  const ContextCompany({
    required this.id,
    this.name,
    this.gstin,
    this.pan,
    this.state,
    this.stateCode,
    required this.eInvoiceEnabled,
    required this.eWayBillEnabled,
  });

  factory ContextCompany.fromJson(Map<String, dynamic> json) {
    return ContextCompany(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString(),
      gstin: json['gstin']?.toString(),
      pan: json['pan']?.toString(),
      state: json['state']?.toString(),
      stateCode: json['state_code']?.toString(),
      eInvoiceEnabled: json['e_invoice_enabled'] == true,
      eWayBillEnabled: json['e_way_bill_enabled'] == true,
    );
  }
}

class ContextGstinItem {
  final int id;
  final String gstin;
  final String? tradeName;
  final bool isPrimary;
  final bool eInvoiceEnabled;
  final bool eWayBillEnabled;

  const ContextGstinItem({
    required this.id,
    required this.gstin,
    this.tradeName,
    required this.isPrimary,
    required this.eInvoiceEnabled,
    required this.eWayBillEnabled,
  });

  factory ContextGstinItem.fromJson(Map<String, dynamic> json) {
    return ContextGstinItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      gstin: json['gstin']?.toString() ?? '',
      tradeName: json['trade_name']?.toString(),
      isPrimary: json['is_primary'] == true,
      eInvoiceEnabled: json['e_invoice_enabled'] == true,
      eWayBillEnabled: json['e_way_bill_enabled'] == true,
    );
  }
}

class ContextBranch {
  final int id;
  final String name;
  final bool isDefault;

  const ContextBranch({
    required this.id,
    required this.name,
    required this.isDefault,
  });

  factory ContextBranch.fromJson(Map<String, dynamic> json) {
    return ContextBranch(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      isDefault: json['is_default'] == true,
    );
  }
}

class ContextPlan {
  final String? name;
  final String? expiryDate;
  final bool isActive;
  final int? daysLeft;

  const ContextPlan({
    this.name,
    this.expiryDate,
    required this.isActive,
    this.daysLeft,
  });

  factory ContextPlan.fromJson(Map<String, dynamic> json) {
    return ContextPlan(
      name: json['name']?.toString(),
      expiryDate: json['expiry_date']?.toString(),
      isActive: json['is_active'] == true,
      daysLeft: (json['days_left'] as num?)?.toInt(),
    );
  }
}

class CompanyContextModel {
  final ContextUser user;
  final ContextCompany company;
  final List<ContextGstinItem> gstins;
  final List<String> financialYears;
  final String currentFinancialYear;
  final List<ContextBranch> branches;
  final int currentBranchId;
  final Map<String, List<String>> permissions;
  final ContextPlan plan;
  final int apiCreditsLeft;

  const CompanyContextModel({
    required this.user,
    required this.company,
    required this.gstins,
    required this.financialYears,
    required this.currentFinancialYear,
    required this.branches,
    required this.currentBranchId,
    required this.permissions,
    required this.plan,
    required this.apiCreditsLeft,
  });

  bool hasPermission(String module, String action) {
    final actions = permissions[module];
    if (actions == null) return true; // Permissive when permission map is sparse
    return actions.contains(action);
  }

  factory CompanyContextModel.fromJson(Map<String, dynamic> json) {
    final perms = <String, List<String>>{};
    final rawPerms = json['permissions'];
    if (rawPerms is Map) {
      rawPerms.forEach((k, v) {
        if (v is List) {
          perms[k.toString()] = v.map((e) => e.toString()).toList();
        }
      });
    }

    return CompanyContextModel(
      user: ContextUser.fromJson(
        (json['user'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      company: ContextCompany.fromJson(
        (json['company'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      gstins: ((json['gstins'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => ContextGstinItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      financialYears: ((json['financial_years'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      currentFinancialYear: json['current_financial_year']?.toString() ?? '2026-27',
      branches: ((json['branches'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => ContextBranch.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      currentBranchId: (json['current_branch_id'] as num?)?.toInt() ?? 0,
      permissions: perms,
      plan: ContextPlan.fromJson(
        (json['plan'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      apiCreditsLeft:
          ((json['api_wallet'] as Map?)?['credits_left'] as num?)?.toInt() ?? 0,
    );
  }

  /// Offline fallback context matching active workspace company defaults.
  factory CompanyContextModel.defaultFallback() {
    return const CompanyContextModel(
      user: ContextUser(
        id: 1,
        name: 'Business Owner',
        email: 'owner@gstsof.com',
        mobile: '+919477317207',
        isOwner: true,
      ),
      company: ContextCompany(
        id: 1,
        name: 'GE T&D INDIA LIMITED',
        gstin: '05AAACG2115R1ZN',
        pan: 'AAACG2115R',
        state: 'Uttarakhand',
        stateCode: '05',
        eInvoiceEnabled: true,
        eWayBillEnabled: true,
      ),
      gstins: [
        ContextGstinItem(
          id: 1,
          gstin: '05AAACG2115R1ZN',
          tradeName: 'GE T&D INDIA LIMITED',
          isPrimary: true,
          eInvoiceEnabled: true,
          eWayBillEnabled: true,
        ),
      ],
      financialYears: ['2026-27', '2025-26', '2024-25'],
      currentFinancialYear: '2026-27',
      branches: [
        ContextBranch(id: 0, name: 'All Branches', isDefault: true),
      ],
      currentBranchId: 0,
      permissions: {
        'invoice': ['view', 'add', 'edit', 'delete'],
        'customers': ['view', 'add', 'edit', 'delete'],
        'vendors': ['view', 'add', 'edit', 'delete'],
        'dashboard': ['view'],
      },
      plan: ContextPlan(
        name: 'Enterprise GST Plan',
        expiryDate: '2027-03-31',
        isActive: true,
        daysLeft: 99,
      ),
      apiCreditsLeft: 500,
    );
  }
}
