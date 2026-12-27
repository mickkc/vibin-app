
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:vibin_app/api/exceptions/version_mismatch_exception.dart';
import 'package:vibin_app/l10n/app_localizations.dart';

import 'invalid_auth_token_exception.dart';

class ErrorInfo {
  final IconData icon;
  final String message;
  final String description;
  final List<ErrorInfoAction> actions;

  const ErrorInfo({
    required this.icon,
    required this.message,
    required this.description,
    required this.actions
  });
}

class ErrorInfoAction {
  final String title;
  final ErrorInfoActionType action;
  final bool primary;

  ErrorInfoAction({
    required this.title,
    required this.action,
    this.primary = false
  });
}

enum ErrorInfoActionType {
  quit,
  retry,
  reconnect,
  showError
}

ErrorInfo getErrorInfo(BuildContext context, Object? exception) {

  final lm = AppLocalizations.of(context)!;

  switch (exception) {
    case VersionMismatchException vm:
      if (vm.isServerVersionHigher()) {
        return ErrorInfo(
          icon: Icons.devices,
          message: lm.login_connection_newer_server_version_title,
          description: lm.login_connection_newer_server_version_desc(vm.appVersion, vm.appVersion),
          actions: [
            ErrorInfoAction(title: lm.autologin_quit, action: ErrorInfoActionType.quit, primary: true)
          ]
        );
      } else {
        return ErrorInfo(
          icon: Icons.dns,
          message: lm.login_connection_newer_app_version_title,
          description: lm.login_connection_newer_app_version_desc(vm.appVersion, vm.serverVersion),
          actions: [
            ErrorInfoAction(title: lm.autologin_quit, action: ErrorInfoActionType.quit, primary: true),
            ErrorInfoAction(title: lm.autologin_retry, action: ErrorInfoActionType.retry)
          ]
        );
      }
    case InvalidAuthTokenException _:
      return ErrorInfo(
        icon: Icons.login,
        message: lm.login_connection_expired_session_title,
        description: lm.login_connection_expired_session_desc,
        actions: [
          ErrorInfoAction(title: lm.autologin_reconnect, action: ErrorInfoActionType.reconnect, primary: true)
        ]
      );
    case DioException de:
      if (de.error is HandshakeException) {
        return ErrorInfo(
          icon: Icons.handshake,
          message: lm.login_connection_handshake_failed_title,
          description: lm.login_connection_handshake_failed_desc,
          actions: [
            ErrorInfoAction(title: lm.autologin_retry, action: ErrorInfoActionType.retry, primary: true),
            ErrorInfoAction(title: lm.autologin_reconnect, action: ErrorInfoActionType.reconnect)
          ]
        );
      }

      switch (de.type) {
        case DioExceptionType.connectionError:
          return ErrorInfo(
            icon: Icons.wifi_off,
            message: lm.login_connection_error_title,
            description: lm.login_connection_error_desc,
            actions: [
              ErrorInfoAction(title: lm.autologin_retry, action: ErrorInfoActionType.retry, primary: true),
              ErrorInfoAction(title: lm.autologin_reconnect, action: ErrorInfoActionType.reconnect)
            ]
          );
        case DioExceptionType.badCertificate:
          return ErrorInfo(
            icon: Icons.verified,
            message: lm.login_connection_error_bad_cert_title,
            description: lm.login_connection_error_bad_cert_desc,
            actions: [
              ErrorInfoAction(title: lm.autologin_retry, action: ErrorInfoActionType.retry, primary: true),
              ErrorInfoAction(title: lm.autologin_reconnect, action: ErrorInfoActionType.reconnect)
            ]
          );
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.transformTimeout:
          return ErrorInfo(
            icon: Icons.timer,
            message: lm.login_connection_timeout_title,
            description: lm.login_connection_timeout_desc,
            actions: [
              ErrorInfoAction(title: lm.autologin_retry, action: ErrorInfoActionType.retry, primary: true),
              ErrorInfoAction(title: lm.autologin_reconnect, action: ErrorInfoActionType.reconnect)
            ]
          );
        default:
          break;
      }
  }

  return ErrorInfo(
    icon: Icons.error,
    message: lm.dialog_error,
    description: lm.dialog_error_generic_message,
    actions: [
      ErrorInfoAction(title: lm.autologin_retry, action: ErrorInfoActionType.retry, primary: true),
      ErrorInfoAction(title: lm.autologin_reconnect, action: ErrorInfoActionType.reconnect),
      if (exception != null)
        ErrorInfoAction(title: lm.dialog_error_details, action: ErrorInfoActionType.showError)
    ]
  );
}