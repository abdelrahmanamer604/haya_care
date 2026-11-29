import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_health_tips_store.dart';
import 'package:haya_care/features/admin/health_tips/presentation/cubit/admin_health_tips_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class AdminHealthTipsCubit extends Cubit<AdminHealthTipsState> {
  S? _lastS;

  AdminHealthTipsCubit() : super(const AdminHealthTipsState()) {
    LocalHealthTipsStore.revision.addListener(_onRevision);
  }

  void _onRevision() {
    final s = _lastS;
    if (!isClosed && s != null) loadTips(s);
  }

  Future<void> loadTips(S s) async {
    _lastS = s;
    emit(state.copyWith(isLoading: true));
    final tips = await LocalHealthTipsStore.loadTips(s);
    if (isClosed) return;
    emit(state.copyWith(tips: tips, isLoading: false));
  }

  Future<void> saveTip(
    S s, {
    String? id,
    required int categoryId,
    required String category,
    required String title,
    required String description,
  }) async {
    await LocalHealthTipsStore.saveTip(
      s,
      id: id,
      categoryId: categoryId,
      category: category,
      title: title,
      description: description,
    );
  }

  Future<void> deleteTip(S s, String id) async {
    await LocalHealthTipsStore.deleteTip(s, id);
  }

  @override
  Future<void> close() {
    LocalHealthTipsStore.revision.removeListener(_onRevision);
    return super.close();
  }
}
