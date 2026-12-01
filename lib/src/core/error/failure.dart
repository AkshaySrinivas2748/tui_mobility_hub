sealed class Failure {
  const Failure({required this.message, this.code});

  final String message;
  final int? code;
}

final class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'Unable to reach the server.',
    super.code,
  });
}

final class ServerFailure extends Failure {
  const ServerFailure({
    super.message = 'Server encountered an unexpected error.',
    super.code,
  });
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure({super.message = 'The request timed out.', super.code});
}

final class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Failed to read or write local data.',
    super.code,
  });
}

final class ParsingFailure extends Failure {
  const ParsingFailure({
    super.message = 'Failed to parse response data.',
    super.code,
  });
}

final class RouteNotFoundFailure extends Failure {
  const RouteNotFoundFailure({
    super.message = 'No route found for the selected cities.',
    super.code,
  });
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred.',
    super.code,
  });
}

final class FormatFailure extends Failure {
  const FormatFailure({
    super.message = 'An unexpected error occurred.',
    super.code,
  });
}
