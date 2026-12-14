import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stream_transform/stream_transform.dart';

import '../domain/product.dart';
import '../domain/search_products.dart';

sealed class CatalogEvent extends Equatable {
  const CatalogEvent();
  @override
  List<Object?> get props => [];
}

final class CatalogStarted extends CatalogEvent {}

final class CatalogSearchChanged extends CatalogEvent {
  const CatalogSearchChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

final class CatalogCategoryChanged extends CatalogEvent {
  const CatalogCategoryChanged(this.category);
  final String? category;
  @override
  List<Object?> get props => [category];
}

sealed class CatalogState extends Equatable {
  const CatalogState();
  @override
  List<Object?> get props => [];
}

final class CatalogLoading extends CatalogState {}

final class CatalogSuccess extends CatalogState {
  const CatalogSuccess({
    required this.products,
    required this.query,
    required this.category,
  });
  final List<Product> products;
  final String query;
  final String? category;
  @override
  List<Object?> get props => [products, query, category];
}

final class CatalogFailure extends CatalogState {
  const CatalogFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

final class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc(this._searchProducts) : super(CatalogLoading()) {
    on<CatalogStarted>(_onStarted);
    on<CatalogSearchChanged>(_onSearchChanged, transformer: _debounce());
    on<CatalogCategoryChanged>(_onCategoryChanged);
  }

  final SearchProducts _searchProducts;
  String _query = '';
  String? _category;

  EventTransformer<T> _debounce<T>() =>
      (events, mapper) => events
          .debounce(const Duration(milliseconds: 300))
          .asyncExpand(mapper);

  Future<void> _load(Emitter<CatalogState> emit) async {
    emit(CatalogLoading());
    try {
      final result = await _searchProducts(query: _query, category: _category);
      result.fold(
        (failure) => emit(CatalogFailure(failure.message)),
        (products) => emit(
          CatalogSuccess(
            products: products,
            query: _query,
            category: _category,
          ),
        ),
      );
    } catch (_) {
      emit(
        const CatalogFailure('Products could not be loaded. Please try again.'),
      );
    }
  }

  Future<void> _onStarted(CatalogStarted event, Emitter<CatalogState> emit) =>
      _load(emit);

  Future<void> _onSearchChanged(
    CatalogSearchChanged event,
    Emitter<CatalogState> emit,
  ) async {
    _query = event.query;
    await _load(emit);
  }

  Future<void> _onCategoryChanged(
    CatalogCategoryChanged event,
    Emitter<CatalogState> emit,
  ) async {
    _category = event.category;
    await _load(emit);
  }
}
