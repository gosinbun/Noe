/// Protokol State UI seragam di seluruh screen sesuai ARCHITECTURE.md §6.
sealed class UiState<T> {
  const UiState();
}

final class UiLoading<T> extends UiState<T> {
  const UiLoading({this.previousData});

  final T? previousData;
}

final class UiEmpty<T> extends UiState<T> {
  const UiEmpty({required this.reason, required this.ctaLabel});

  final String reason;
  final String ctaLabel;
}

final class UiData<T> extends UiState<T> {
  const UiData(this.value);

  final T value;
}

final class UiError<T> extends UiState<T> {
  const UiError({
    required this.errorCode,
    required this.userMessage,
    this.canRetry = true,
  });

  final String errorCode;
  final String userMessage;
  final bool canRetry;
}
