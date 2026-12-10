part of 'cart_cubit.dart';

extension CartCubitMutations on CartCubit {
  Future<void> updateQuantity(CartItemModel item, int newQty) async {
    if (newQty < 1) return removeItem(item);
    if (newQty > item.inStock) return;

    final seq = ++_mutation;
    final old = state.items;
    final updated = [
      for (final current in old)
        current.id == item.id ? current.copyWith(quantity: newQty) : current,
    ];
    emit(
      state.copyWith(
        items: updated,
        count: _count(updated),
        actionStatus: CartActionStatus.loading,
        action: CartAction.update,
      ),
    );

    final result = await _repo.updateQuantity(
      itemId: item.id,
      quantity: newQty,
    );
    await _applyMutationResult(result, seq, old, CartAction.update);
  }

  Future<void> removeItem(CartItemModel item) async {
    final seq = ++_mutation;
    final old = state.items;
    final updated = old.where((current) => current.id != item.id).toList();
    emit(
      state.copyWith(
        items: updated,
        count: _count(updated),
        actionStatus: CartActionStatus.loading,
        action: CartAction.remove,
      ),
    );

    final result = await _repo.removeItem(item.id);
    await _applyMutationResult(result, seq, old, CartAction.remove);
  }

  Future<void> _applyMutationResult(
    Either<AppFailure, CartModel> result,
    int seq,
    List<CartItemModel> old,
    CartAction action,
  ) async {
    final isLatest = seq == _mutation;
    var applied = false;
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            items: isLatest ? old : null,
            count: isLatest ? _count(old) : null,
            actionStatus: CartActionStatus.failure,
            action: action,
            actionFailure: failure,
          ),
        );
      },
      (cart) {
        if (isLatest) {
          applied = true;
          emit(
            _withCart(
              cart,
              actionStatus: CartActionStatus.success,
              action: action,
            ),
          );
        } else {
          emit(
            state.copyWith(
              actionStatus: CartActionStatus.success,
              action: action,
            ),
          );
        }
      },
    );
    if (applied) await _syncCoupon();
  }
}
