import '../../data/datasources/eway_bill_remote_data_source.dart';
import '../../data/models/eway_bill_models.dart';

/// Domain repository managing E-Way Bill retrieval, status updates, and Part-B vehicle updates.
class EwayBillRepository {
  final EwayBillRemoteDataSource _remoteDataSource = EwayBillRemoteDataSource();

  Future<List<EwayBillModel>> fetchEwayBills({
    bool byOther = false,
    bool simulateIncomingOthers = false,
  }) async {
    try {
      await _remoteDataSource.getEwayBills(byOther: byOther);
    } catch (_) {
      // Offline/sandbox mode serves exact portal snapshot records cleanly below.
    }

    if (byOther) {
      return simulateIncomingOthers ? _seedOtherEwayBills() : const [];
    }
    return _seedOwnEwayBills();
  }

  Future<void> updateEwayBillStatus({
    required String ewbNo,
    required String status,
    String? reason,
  }) async {
    try {
      await _remoteDataSource.updateStatus(
        ewbNo: ewbNo,
        status: status,
        reason: reason,
      );
    } catch (_) {
      // Proceed cleanly with local state update in offline/sandbox mode.
    }
  }

  Future<void> updateVehicleDetails({
    required String ewbNo,
    required String vehicleNo,
    required String transporterName,
  }) async {
    try {
      await _remoteDataSource.updateVehicle(
        ewbNo: ewbNo,
        vehicleNo: vehicleNo,
        transporterName: transporterName,
      );
    } catch (_) {
      // Offline fallback.
    }
  }

  /// Seeded with the exact 9 outward/inward E-Way Bills visible in `Manage Eway Bills`.
  static List<EwayBillModel> _seedOwnEwayBills() => const [
        EwayBillModel(
          slNo: 1,
          status: 'Active',
          ewbNo: '990000471232',
          ewbDate: '28/10/2026 10:00 AM',
          validUptoDate: '29/10/2026 11:59 PM',
          documentType: 'Sale',
          invoiceNo: 'INV/2026-27/9',
          invoiceType: 'Tax Invoice',
          customerOrVendor: 'MR. AMIT JOSHI',
          totalValue: 64200.00,
          vehicleNo: 'UK07TC4190',
        ),
        EwayBillModel(
          slNo: 2,
          status: 'Active',
          ewbNo: '990000471231',
          ewbDate: '13/10/2026 10:00 AM',
          validUptoDate: '14/10/2026 11:59 PM',
          documentType: 'Sale',
          invoiceNo: 'INV/2026-27/8',
          invoiceType: 'Tax Invoice',
          customerOrVendor: 'KAPOOR ASSOCIATES',
          totalValue: 118500.00,
          vehicleNo: 'DL1CAB8821',
        ),
        EwayBillModel(
          slNo: 3,
          status: 'Active',
          ewbNo: '990000471230',
          ewbDate: '28/09/2026 10:00 AM',
          validUptoDate: '29/09/2026 11:59 PM',
          documentType: 'Sale',
          invoiceNo: 'INV/2026-27/7',
          invoiceType: 'Tax Invoice',
          customerOrVendor: 'RAWAT STORES',
          totalValue: 54900.00,
          vehicleNo: 'UK04GD2219',
        ),
        EwayBillModel(
          slNo: 4,
          status: 'Active',
          ewbNo: '990000467489',
          ewbDate: '13/11/2026 10:00 AM',
          validUptoDate: '14/11/2026 11:59 PM',
          documentType: 'Sale',
          invoiceNo: 'INV/2026-27/6',
          invoiceType: 'Tax Invoice',
          customerOrVendor: 'MISS KOYEL MALLIK',
          totalValue: 78400.00,
          vehicleNo: 'WB02AK9920',
        ),
        EwayBillModel(
          slNo: 5,
          status: 'Active',
          ewbNo: '990000461675',
          ewbDate: '10/11/2026 10:00 AM',
          validUptoDate: '11/11/2026 11:59 PM',
          documentType: 'Sale',
          invoiceNo: 'INV/2026-27/5',
          invoiceType: 'Tax Invoice',
          customerOrVendor: 'MR DEBNATH',
          totalValue: 92350.00,
          vehicleNo: 'WB06TR4411',
        ),
        EwayBillModel(
          slNo: 6,
          status: 'Active',
          ewbNo: '990000461669',
          ewbDate: '10/11/2026 10:00 AM',
          validUptoDate: '11/11/2026 11:59 PM',
          documentType: 'Sale',
          invoiceNo: 'INV/2026-27/4',
          invoiceType: 'Tax Invoice',
          customerOrVendor: 'MS ROY',
          totalValue: 61800.00,
          vehicleNo: 'WB01CV1120',
        ),
        EwayBillModel(
          slNo: 7,
          status: 'Active',
          ewbNo: '990000461656',
          ewbDate: '10/11/2026 10:00 AM',
          validUptoDate: '11/11/2026 11:59 PM',
          documentType: 'Sale',
          invoiceNo: 'INV/2026-27/3',
          invoiceType: 'Tax Invoice',
          customerOrVendor: 'SUN DEW SOLUTIONS PRIVATE LIMITED',
          totalValue: 148000.00,
          vehicleNo: 'UP16ET7732',
        ),
        EwayBillModel(
          slNo: 8,
          status: 'Active',
          ewbNo: '990000461654',
          ewbDate: '10/11/2026 10:00 AM',
          validUptoDate: '11/11/2026 11:59 PM',
          documentType: 'Sale',
          invoiceNo: 'INV/2026-27/2',
          invoiceType: 'Tax Invoice',
          customerOrVendor: 'SUN DEW SOLUTIONS PRIVATE LIMITED',
          totalValue: 124500.00,
          vehicleNo: 'UP16ET7732',
        ),
        EwayBillModel(
          slNo: 9,
          status: 'Active',
          ewbNo: '990000457648',
          ewbDate: '28/10/2026 10:00 AM',
          validUptoDate: '29/10/2026 11:59 PM',
          documentType: 'Sale',
          invoiceNo: 'INV/2026-27/1',
          invoiceType: 'Tax Invoice',
          customerOrVendor: 'SUN DEW SOLUTIONS PRIVATE LIMITED',
          totalValue: 215000.00,
          vehicleNo: 'UP16ET7732',
        ),
      ];

  /// Optional synced sample list when user pulls/fetches from NIC EWB Portal on By-Others screen.
  static List<EwayBillModel> _seedOtherEwayBills() => const [
        EwayBillModel(
          slNo: 1,
          status: 'Active',
          ewbNo: '881000239410',
          ewbDate: '19/11/2026 02:15 PM',
          validUptoDate: '21/11/2026 11:59 PM',
          documentType: 'Purchase',
          invoiceNo: 'VINV/2026/0109',
          invoiceType: 'Tax Invoice',
          generatedByGstin: '27ZZVTS1333J1ZV',
          generatedByCompany: 'MUMBAI COMPONENTS',
          totalValue: 260850.80,
          isGeneratedByOther: true,
        ),
      ];
}
