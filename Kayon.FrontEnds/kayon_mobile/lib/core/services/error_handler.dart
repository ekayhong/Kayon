/// Error Handler Service
/// Centralized error handling for the entire application
library;

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

enum ErrorType {
  network,
  validation,
  authentication,
  server,
  unknown,
}

class AppError {
  final String message;
  final ErrorType type;
  final String? code;
  final dynamic originalError;

  const AppError({
    required this.message,
    required this.type,
    this.code,
    this.originalError,
  });

  factory AppError.network([String? message]) {
    return AppError(
      message: message ?? 'Network connection error',
      type: ErrorType.network,
    );
  }

  factory AppError.validation(String message) {
    return AppError(
      message: message,
      type: ErrorType.validation,
    );
  }

  factory AppError.authentication([String? message]) {
    return AppError(
      message: message ?? 'Authentication failed',
      type: ErrorType.authentication,
    );
  }

  factory AppError.server([String? message]) {
    return AppError(
      message: message ?? 'Server error occurred',
      type: ErrorType.server,
    );
  }

  factory AppError.unknown([String? message]) {
    return AppError(
      message: message ?? 'An unexpected error occurred',
      type: ErrorType.unknown,
    );
  }
}

class ErrorHandler {
  static AppError handleError(dynamic error) {
    if (error is DioException) {
      return _handleDioError(error);
    }
    
    if (error is AppError) {
      return error;
    }

    return AppError.unknown(error.toString());
  }

  static AppError _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppError.network('Connection timeout');
      
      case DioExceptionType.connectionError:
        return AppError.network('No internet connection');
      
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        
        switch (statusCode) {
          case 400:
            return AppError.validation(
              data?['message'] ?? 'Invalid request'
            );
          case 401:
            return AppError.authentication('Invalid credentials');
          case 403:
            return AppError.authentication('Access denied');
          case 404:
            return AppError.server('Resource not found');
          case 409:
            return AppError.validation(
              data?['message'] ?? 'Conflict occurred'
            );
          case 500:
            return AppError.server('Internal server error');
          default:
            return AppError.server(
              data?['message'] ?? 'Server error ($statusCode)'
            );
        }
      
      default:
        return AppError.unknown(error.message);
    }
  }

  static void showError(BuildContext context, AppError error) {
    final color = _getErrorColor(error.type);
    final icon = _getErrorIcon(error.type);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(error.message)),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  static Color _getErrorColor(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return Colors.orange;
      case ErrorType.validation:
        return Colors.amber;
      case ErrorType.authentication:
        return Colors.red;
      case ErrorType.server:
        return Colors.deepOrange;
      case ErrorType.unknown:
        return Colors.grey;
    }
  }

  static IconData _getErrorIcon(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return Icons.wifi_off;
      case ErrorType.validation:
        return Icons.warning;
      case ErrorType.authentication:
        return Icons.lock;
      case ErrorType.server:
        return Icons.error;
      case ErrorType.unknown:
        return Icons.help_outline;
    }
  }
}