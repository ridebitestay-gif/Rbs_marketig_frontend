import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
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
    : super(const CategoriesState(items: [], isLoading: false));

  final ApiService _api;

  Future<void> loadCategories({int page = 1, int limit = 50}) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final data = await _api.get(
        ApiConstants.categories,
        queryParameters: {'page': page, 'limit': limit},
      );
      final rawItems = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? [])
          : (data is List ? data : <dynamic>[]);
      final parsed = rawItems
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(CategoriesState(items: parsed, isLoading: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<String?> addCategory(CategoryModel category) async {
    try {
      final data = await _api.post(
        ApiConstants.categories,
        data: category.toJson(),
      );
      if (data is Map<String, dynamic>) {
        final created = CategoryModel.fromJson(data);
        emit(state.copyWith(items: [created, ...state.items]));
        return null;
      }
      await loadCategories();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateCategory(CategoryModel updated) async {
    try {
      final data = await _api.put(
        ApiConstants.categoryById(updated.id),
        data: {
          'name': updated.name,
          'description': updated.description,
          'sub_categories': updated.subCategories,
          'is_active': updated.isActive,
        },
      );
      final saved = data is Map<String, dynamic>
          ? CategoryModel.fromJson(data)
          : updated;
      emit(
        state.copyWith(
          items: [
            for (final c in state.items)
              if (c.id == updated.id) saved else c,
          ],
        ),
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> toggleActive(String id) async {
    final target = state.items.where((c) => c.id == id).firstOrNull;
    if (target == null) return 'Category not found';
    return updateCategory(target.copyWith(isActive: !target.isActive));
  }

  Future<String?> deleteCategory(String id) async {
    try {
      await _api.delete(ApiConstants.categoryById(id));
      emit(
        state.copyWith(items: state.items.where((c) => c.id != id).toList()),
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
}
