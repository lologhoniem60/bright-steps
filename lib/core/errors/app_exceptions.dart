import 'package:dio/dio.dart';

class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException({
    required this.message,
    this.statusCode,
  });

  @override
  String toString() => message;

  static AppException fromError(Object error) {
    if (error is AppException) return error;
    if (error is DioException) return fromDioException(error);
    return const UnknownException();
  }

  static AppException fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const RequestTimeoutException();
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.cancel:
        return const AppException(
          message: 'Request was cancelled. Please try again.',
        );
      case DioExceptionType.badCertificate:
        return const AppException(
          message: 'Unable to establish a secure connection.',
        );
      case DioExceptionType.badResponse:
        return _fromBadResponse(e.response);
      case DioExceptionType.unknown:
        final msg = e.message?.toLowerCase() ?? '';
        if (msg.contains('socketexception') || msg.contains('network')) {
          return const NetworkException();
        }
        return const UnknownException();
    }
  }

  static AppException _fromBadResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final serverMessage = extractServerMessage(response?.data);

    switch (statusCode) {
      case 400:
        return BadRequestException(
          message: serverMessage ??
              'Invalid request. Please check your input and try again.',
          statusCode: statusCode,
        );
      case 401:
        return UnauthorizedException(
          message: serverMessage ??
              'Invalid email or password. Please check your credentials.',
          statusCode: statusCode,
        );
      case 403:
        return ForbiddenException(
          message: serverMessage ??
              'You do not have permission to perform this action.',
          statusCode: statusCode,
        );
      case 404:
        return NotFoundException(
          message: serverMessage ?? 'The requested resource was not found.',
          statusCode: statusCode,
        );
      case 409:
        return ConflictException(
          message: serverMessage ?? 'This account or record already exists.',
          statusCode: statusCode,
        );
      case 422:
        return BadRequestException(
          message:
              serverMessage ?? 'Please check the entered data and try again.',
          statusCode: statusCode,
        );
      default:
        if (statusCode != null && statusCode >= 500) {
          return ServerException(
            message: serverMessage ??
                'Server is currently unavailable. Please try again later.',
            statusCode: statusCode,
          );
        }
        return AppException(
          message: serverMessage ?? 'Something went wrong. Please try again.',
          statusCode: statusCode,
        );
    }
  }

  /// Extracts a clean user-facing message from `.NET` API error payloads
  /// (custom `{ message }`, ProblemDetails `{ title, errors }`, or plain string).
  static String? extractServerMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }

      final error = data['error'];
      if (error is String && error.trim().isNotEmpty) {
        return error.trim();
      }

      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        for (final value in errors.values) {
          if (value is List && value.isNotEmpty) {
            final first = value.first.toString().trim();
            if (first.isNotEmpty) return first;
          } else if (value is String && value.trim().isNotEmpty) {
            return value.trim();
          }
        }
      }

      final title = data['title'];
      if (title is String && title.trim().isNotEmpty) {
        return title.trim();
      }
    } else if (data is String) {
      final trimmed = data.trim();
      if (trimmed.isNotEmpty && !trimmed.startsWith('<!DOCTYPE') && !trimmed.startsWith('<html')) {
        return trimmed;
      }
    }
    return null;
  }
}

class NetworkException extends AppException {
  const NetworkException({
    super.message =
        'No internet connection. Please check your network and try again.',
  });
}

class RequestTimeoutException extends AppException {
  const RequestTimeoutException({
    super.message =
        'Connection timed out. Please check your internet and try again.',
  });
}

class BadRequestException extends AppException {
  const BadRequestException({
    required super.message,
    super.statusCode = 400,
  });
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({
    required super.message,
    super.statusCode = 401,
  });
}

class ForbiddenException extends AppException {
  const ForbiddenException({
    required super.message,
    super.statusCode = 403,
  });
}

class NotFoundException extends AppException {
  const NotFoundException({
    required super.message,
    super.statusCode = 404,
  });
}

class ConflictException extends AppException {
  const ConflictException({
    required super.message,
    super.statusCode = 409,
  });
}

class ServerException extends AppException {
  const ServerException({
    required super.message,
    super.statusCode = 500,
  });
}

class UnknownException extends AppException {
  const UnknownException({
    super.message = 'Something went wrong. Please try again.',
    super.statusCode = 500,
  });
}
