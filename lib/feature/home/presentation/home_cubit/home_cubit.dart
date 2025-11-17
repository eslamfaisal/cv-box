import 'package:cv_box/feature/home/data/model/category_model.dart';
import 'package:cv_box/feature/home/domain/usecase/get_category_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final GetCategoryUseCase _getCategoryUseCase;
  HomeCubit({required GetCategoryUseCase getCategoryUseCase})
    : _getCategoryUseCase = getCategoryUseCase,

      super(HomeInitial());

  Future<void> getCategories() async {
    emit(CategoryLoading());
    final result = await _getCategoryUseCase.call();
    result.fold(
      (failure) => emit(CategoryError(failure)),
      (categories) => emit(CategoryLoaded(categories)),
    );
  }
}
