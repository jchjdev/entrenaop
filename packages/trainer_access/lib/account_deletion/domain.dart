enum AccountDeletionState { requested, review }

class AccountDeletionRequest {
  const AccountDeletionRequest({
    required this.id,
    required this.state,
    required this.requestedAt,
  });

  final String id;
  final AccountDeletionState state;
  final DateTime requestedAt;
}

abstract interface class AccountDeletionRepository {
  Future<AccountDeletionRequest?> current();
  Future<AccountDeletionRequest> request(String confirmation);
}

class AccountDeletionReceipt {
  const AccountDeletionReceipt({
    required this.completed,
    this.accountRemoved = false,
  });
  final bool completed;
  final bool accountRemoved;
}

abstract interface class AccountDeletionReceiptRepository {
  Future<AccountDeletionReceipt?> find(String reference);
}

enum AccountDeletionFailure {
  identity,
  secondFactor,
  confirmation,
  unavailable,
}

class AccountDeletionException implements Exception {
  const AccountDeletionException(this.failure);
  final AccountDeletionFailure failure;
}
