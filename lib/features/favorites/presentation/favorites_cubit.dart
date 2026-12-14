import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds the ids of products the associate has hearted.
final class FavoritesCubit extends Cubit<Set<String>> {
  FavoritesCubit() : super(const <String>{});

  void toggle(String productId) {
    final next = {...state};
    if (!next.remove(productId)) next.add(productId);
    emit(next);
  }
}
