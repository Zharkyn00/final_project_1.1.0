import 'package:finwise/core/api/api_exception.dart';

/// The four states every list in the app has.
sealed class ViewState<T> {
  const ViewState();
}

final class Loading<T> extends ViewState<T> {
  const Loading();
}

final class Empty<T> extends ViewState<T> {
  const Empty();
}

final class Failure<T> extends ViewState<T> {
  const Failure(this.error);

  final ApiException error;
}

final class Ready<T> extends ViewState<T> {
  const Ready(this.data);

  final T data;
}
