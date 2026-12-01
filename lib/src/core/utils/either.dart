sealed class Either<L, R> {
  const Either();

  bool get isLeft => this is Left<L, R>;
  bool get isRight => this is Right<L, R>;

  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) {
    return switch (this) {
      Left<L, R>(value: final value) => onLeft(value),
      Right<L, R>(value: final value) => onRight(value),
    };
  }
}

final class Left<L, R> extends Either<L, R> {
  const Left(this.value);

  final L value;
}

final class Right<L, R> extends Either<L, R> {
  const Right(this.value);

  final R value;
}
