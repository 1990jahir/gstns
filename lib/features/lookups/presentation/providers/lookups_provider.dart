import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/lookup_models.dart';
import '../../domain/repositories/lookups_repository.dart';

export '../../data/models/lookup_models.dart';

final lookupsRepositoryProvider = Provider((ref) => LookupsRepository());

final lookupStatesProvider = FutureProvider<List<LookupStateItem>>((ref) async {
  final res = await ref.watch(lookupsRepositoryProvider).getStates();
  return res.data ?? LookupStateItem.defaults;
});

final lookupUomsProvider = FutureProvider<List<LookupUomItem>>((ref) async {
  final res = await ref.watch(lookupsRepositoryProvider).getUoms();
  return res.data ?? LookupUomItem.defaults;
});

final lookupGstRatesProvider = FutureProvider<List<LookupGstRateItem>>((ref) async {
  final res = await ref.watch(lookupsRepositoryProvider).getGstRates();
  return res.data ?? LookupGstRateItem.defaults;
});

final lookupPaymentModesProvider = FutureProvider<List<LookupPaymentModeItem>>((ref) async {
  final res = await ref.watch(lookupsRepositoryProvider).getPaymentModes();
  return res.data ?? LookupPaymentModeItem.defaults;
});

final lookupTdsSectionsProvider = FutureProvider<List<LookupTdsSectionItem>>((ref) async {
  final res = await ref.watch(lookupsRepositoryProvider).getTdsSections();
  return res.data ?? LookupTdsSectionItem.defaults;
});

final lookupGstTreatmentsProvider = FutureProvider<List<LookupGstTreatmentItem>>((ref) async {
  final res = await ref.watch(lookupsRepositoryProvider).getGstTreatments();
  return res.data ?? LookupGstTreatmentItem.defaults;
});

final lookupCancelReasonsProvider =
    FutureProvider.family<List<LookupCancelReasonItem>, String?>((ref, target) async {
  final res = await ref.watch(lookupsRepositoryProvider).getCancelReasons(target: target);
  return res.data ?? LookupCancelReasonItem.defaults;
});

final lookupDocumentSeriesProvider =
    FutureProvider.family<LookupDocumentSeriesResult, String>((ref, docType) async {
  final res = await ref.watch(lookupsRepositoryProvider).getDocumentSeries(type: docType);
  return res.data ?? LookupDocumentSeriesResult.defaultForType(docType);
});
