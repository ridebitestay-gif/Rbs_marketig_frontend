import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/demo_seed_data.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';

class CategoriesState extends Equatable {
  const CategoriesState({
    required this.items,
    required this.isLoading,
    this.errorMessage,
  });

  final List<CategoryModel> items;
  final bool isLoading;
  final String? errorMessage;

  CategoriesState copyWith({
    List<CategoryModel>? items,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CategoriesState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, errorMessage];
}

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this._api)
    : super(
        const CategoriesState(items: DemoSeedData.categories, isLoading: false),
      );

  final ApiService _api;

  Future<void> loadCategories({int page = 1, int limit = 20}) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final data = await _api.get(
        ApiConstants.categories,
        queryParameters: {'page': page, 'limit': limit},
      );
      final rawItems = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      if (rawItems.isNotEmpty) {
        final parsed = rawItems
            .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(CategoriesState(items: parsed, isLoading: false));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(isLoading: false));
  }

  Future<void> addCategory(CategoryModel category) async {
    try {
      final data = await _api.post(
        ApiConstants.categories,
        data: category.toJson(),
      );
      if (data is Map<String, dynamic>) {
        final created = CategoryModel.fromJson(data);
        emit(state.copyWith(items: [created, ...state.items]));
        return;
      }
    } catch (_) {}
    emit(state.copyWith(items: [category, ...state.items]));
  }

  Future<void> updateCategory(CategoryModel updated) async {
    try {
      await _api.put(
        ApiConstants.categoryById(updated.id),
        data: updated.toJson(),
      );
    } catch (_) {}
    emit(
      state.copyWith(
        items: [
          for (final c in state.items)
            if (c.id == updated.id) updated else c,
        ],
      ),
    );
  }

  Future<void> toggleActive(String id) async {
    final target = state.items.where((c) => c.id == id).firstOrNull;
    if (target == null) return;
    await updateCategory(target.copyWith(isActive: !target.isActive));
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _api.delete(ApiConstants.categoryById(id));
    } catch (_) {}
    emit(state.copyWith(items: state.items.where((c) => c.id != id).toList()));
  }
}
