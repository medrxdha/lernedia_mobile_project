class ReturnResult<T> {
  final bool state;
  final String message;
  final T? data;

  const ReturnResult({
    required this.state,
    this.message = '',
    this.data,
  });

  factory ReturnResult.success({T? data, String message = ''}) {
    return ReturnResult(state: true, message: message, data: data);
  }

  factory ReturnResult.error(String message) {
    return ReturnResult(state: false, message: message);
  }
}