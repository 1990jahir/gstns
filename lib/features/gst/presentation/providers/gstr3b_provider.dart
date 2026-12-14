import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/gstr3b_models.dart';
import '../../domain/repositories/gst_repository.dart';
import 'gst_inward_provider.dart';
import 'gst_provider.dart';

class Gstr3bUiState {
  final Gstr3bReturnModel returnData;
  final bool isFetching;
  final bool isSaving;
  final bool isGeneratingSystem;

  const Gstr3bUiState({
    required this.returnData,
    this.isFetching = false,
    this.isSaving = false,
    this.isGeneratingSystem = false,
  });

  Gstr3bUiState copyWith({
    Gstr3bReturnModel? returnData,
    bool? isFetching,
    bool? isSaving,
    bool? isGeneratingSystem,
  }) {
    return Gstr3bUiState(
      returnData: returnData ?? this.returnData,
      isFetching: isFetching ?? this.isFetching,
      isSaving: isSaving ?? this.isSaving,
      isGeneratingSystem: isGeneratingSystem ?? this.isGeneratingSystem,
    );
  }
}

/// Clean Architecture Presentation Notifier delegating all API/domain operations to [GstRepository].
class Gstr3bNotifier extends StateNotifier<Gstr3bUiState> {
  final GstRepository _repository;

  Gstr3bNotifier(this._repository)
      : super(Gstr3bUiState(
          returnData: Gstr3bReturnModel(
            gstin: kGstCompanies.first,
            legalName: 'GE T&D INDIA LIMITED',
            returnPeriod: 'Nov 2026',
            status: 'Pending',
            dueDate: '20/12/2026',
            tables: GstRepository.buildGstr3bTables(populated: false),
          ),
        ));

  Future<void> setCompany(String gstin) async {
    state = state.copyWith(isFetching: true);
    final updated = await _repository.fetchGstr3bReturn(
      gstin: gstin,
      period: state.returnData.returnPeriod,
      systemGenerated: state.returnData.hasSystemGeneratedSummary,
    );
    state = state.copyWith(returnData: updated, isFetching: false);
  }

  Future<void> setPeriod(String period) async {
    state = state.copyWith(isFetching: true);
    final updated = await _repository.fetchGstr3bReturn(
      gstin: state.returnData.gstin,
      period: period,
    );
    state = state.copyWith(returnData: updated, isFetching: false);
  }

  Future<void> fetchGstr3b() async {
    state = state.copyWith(isFetching: true);
    final fetched = await _repository.fetchGstr3bReturn(
      gstin: state.returnData.gstin,
      period: state.returnData.returnPeriod,
      systemGenerated: true,
    );
    state = state.copyWith(returnData: fetched, isFetching: false);
  }

  Future<void> generateSystemGstr3b() async {
    state = state.copyWith(isGeneratingSystem: true);
    final generated = await _repository.fetchGstr3bReturn(
      gstin: state.returnData.gstin,
      period: state.returnData.returnPeriod,
      systemGenerated: true,
    );
    state = state.copyWith(returnData: generated, isGeneratingSystem: false);
  }

  void updateTableDetails(
    Gstr3bTableId tableId,
    List<Gstr3bTableRowDetail> updatedRows,
  ) {
    final nextTables = state.returnData.tables.map((t) {
      if (t.id != tableId) return t;
      return _repository.recalculateTable(t.copyWith(details: updatedRows));
    }).toList();

    state = state.copyWith(
      returnData: state.returnData.copyWith(
        tables: nextTables,
        status: state.returnData.status == 'Filed' ? 'Filed' : 'Pending',
      ),
    );
  }

  Future<void> saveGstr3b() async {
    state = state.copyWith(isSaving: true);
    final saved = await _repository.saveGstr3bReturn(state.returnData);
    state = state.copyWith(returnData: saved, isSaving: false);
  }

  Future<void> fileGstr3b() async {
    state = state.copyWith(isSaving: true);
    final filed = await _repository.fileGstr3bReturn(state.returnData);
    state = state.copyWith(returnData: filed, isSaving: false);
  }
}

final gstr3bNotifierProvider =
    StateNotifierProvider<Gstr3bNotifier, Gstr3bUiState>(
  (ref) => Gstr3bNotifier(ref.read(gstRepositoryProvider)),
);
