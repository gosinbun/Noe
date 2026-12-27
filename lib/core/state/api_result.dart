/// Detail kesalahan terstruktur sesuai amplop kontrak ARCHITECTURE.md §5.
final class ApiErrorDetail {
  const ApiErrorDetail({
    required this.code,
    this.field,
    required this.detail,
  });

  final String code;
  final String? field;
  final String detail;

  Map<String, Object?> toJson() => <String, Object?>{
    'code': code,
    'field': field,
    'detail': detail,
  };
}

/// Amplop respons seragam lintas-batas (`MethodChannel` & `GeminiApiClient`).
final class ApiResult<T> {
  const ApiResult._({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory ApiResult.ok(T data, {String message = 'Operation succeeded.'}) {
    return ApiResult<T>._(success: true, message: message, data: data);
  }

  factory ApiResult.fail({
    required String message,
    required String code,
    String? field,
    String? detail,
  }) {
    return ApiResult<T>._(
      success: false,
      message: message,
      errors: <ApiErrorDetail>[
        ApiErrorDetail(code: code, field: field, detail: detail ?? message),
      ],
    );
  }

  final bool success;
  final String message;
  final T? data;
  final List<ApiErrorDetail>? errors;

  String get primaryErrorCode {
    final list = errors;
    if (list == null || list.isEmpty) return 'UNKNOWN';
    return list.first.code;
  }

  String get primaryErrorDetail {
    final list = errors;
    if (list == null || list.isEmpty) return message;
    return list.first.detail;
  }
}
