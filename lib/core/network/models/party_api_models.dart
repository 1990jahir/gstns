/// Shared DTOs for Apidog Customer & Vendor (`/api/v1/customers` & `/api/v1/vendors`) schemas:
/// - `[19461591] Pagination`
/// - `[19462953] PartyCan`
/// - `[19462954] PartyListItem`
/// - `[19462955] PartyAddress`
/// - `[19462956] Party`
class PaginationMeta {
  final int page;
  final int perPage;
  final int total;
  final int lastPage;

  const PaginationMeta({
    this.page = 1,
    this.perPage = 50,
    this.total = 0,
    this.lastPage = 1,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const PaginationMeta();
    return PaginationMeta(
      page: (json['page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 50,
      total: (json['total'] as num?)?.toInt() ?? 0,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
    );
  }
}

class PartyCan {
  final bool edit;
  final bool delete;
  final bool status;

  const PartyCan({
    this.edit = true,
    this.delete = true,
    this.status = true,
  });

  factory PartyCan.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const PartyCan();
    return PartyCan(
      edit: json['edit'] == true,
      delete: json['delete'] == true,
      status: json['status'] == true,
    );
  }
}

class LookupRef {
  final int id;
  final String name;

  const LookupRef({required this.id, required this.name});

  factory LookupRef.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const LookupRef(id: 0, name: '');
    return LookupRef(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }
}

class PartyListItemDto {
  final int id;
  final String displayName;
  final String? companyName;
  final String name;
  final String? gstin;
  final String? pan;
  final String? mobile;
  final String? email;
  final LookupRef? gstTreatment;
  final LookupRef? state;
  final String status; // "active" | "inactive"
  final double balanceDue;
  final PartyCan can;

  const PartyListItemDto({
    required this.id,
    required this.displayName,
    this.companyName,
    required this.name,
    this.gstin,
    this.pan,
    this.mobile,
    this.email,
    this.gstTreatment,
    this.state,
    required this.status,
    required this.balanceDue,
    this.can = const PartyCan(),
  });

  factory PartyListItemDto.fromJson(Map<String, dynamic> json) {
    return PartyListItemDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      displayName: json['display_name']?.toString() ?? '',
      companyName: json['company_name']?.toString(),
      name: json['name']?.toString() ?? '',
      gstin: json['gstin']?.toString(),
      pan: json['pan']?.toString(),
      mobile: json['mobile']?.toString(),
      email: json['email']?.toString(),
      gstTreatment: json['gst_treatment'] is Map
          ? LookupRef.fromJson(Map<String, dynamic>.from(json['gst_treatment'] as Map))
          : null,
      state: json['state'] is Map
          ? LookupRef.fromJson(Map<String, dynamic>.from(json['state'] as Map))
          : null,
      status: json['status']?.toString() ?? 'active',
      balanceDue: (json['balance_due'] as num?)?.toDouble() ?? 0.0,
      can: PartyCan.fromJson(
        json['can'] is Map ? Map<String, dynamic>.from(json['can'] as Map) : null,
      ),
    );
  }
}

class PaginatedPartiesDto {
  final List<PartyListItemDto> items;
  final PaginationMeta pagination;

  const PaginatedPartiesDto({
    required this.items,
    required this.pagination,
  });

  factory PaginatedPartiesDto.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List?) ?? const [];
    return PaginatedPartiesDto(
      items: rawItems
          .whereType<Map>()
          .map((e) => PartyListItemDto.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      pagination: PaginationMeta.fromJson(
        json['pagination'] is Map
            ? Map<String, dynamic>.from(json['pagination'] as Map)
            : null,
      ),
    );
  }
}

class PartyDto {
  final int id;
  final String displayName;
  final String contactType;
  final String? title;
  final String firstName;
  final String lastName;
  final String? companyName;
  final String? gstin;
  final String? pan;
  final String? email;
  final String? mobile;
  final LookupRef? gstTreatment;
  final String status;
  final double balanceDue;
  final PartyCan can;

  const PartyDto({
    required this.id,
    required this.displayName,
    required this.contactType,
    this.title,
    required this.firstName,
    required this.lastName,
    this.companyName,
    this.gstin,
    this.pan,
    this.email,
    this.mobile,
    this.gstTreatment,
    required this.status,
    required this.balanceDue,
    this.can = const PartyCan(),
  });

  factory PartyDto.fromJson(Map<String, dynamic> json) {
    return PartyDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      displayName: json['display_name']?.toString() ?? '',
      contactType: json['contact_type']?.toString() ?? 'business',
      title: json['title']?.toString(),
      firstName: json['first_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      companyName: json['company_name']?.toString(),
      gstin: json['gstin']?.toString(),
      pan: json['pan']?.toString(),
      email: json['email']?.toString(),
      mobile: json['mobile']?.toString(),
      gstTreatment: json['gst_treatment'] is Map
          ? LookupRef.fromJson(Map<String, dynamic>.from(json['gst_treatment'] as Map))
          : null,
      status: json['status']?.toString() ?? 'active',
      balanceDue: (json['balance_due'] as num?)?.toDouble() ?? 0.0,
      can: PartyCan.fromJson(
        json['can'] is Map ? Map<String, dynamic>.from(json['can'] as Map) : null,
      ),
    );
  }
}
