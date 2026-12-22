import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_response.dart';
import '../models/auth_models.dart';
import '../models/company_context_model.dart';
import '../models/gstin_lookup_model.dart';

/// Remote Data Source handling all Auth, Company Context, GSTIN Lookup, and Sign-up APIs
/// using Dio + singleton [ApiResponseHandler] and [ApiErrorHandler].
class AuthRemoteDataSource {
  final Dio _dio = ApiClient().dio;

  Future<AuthResponse> login(
    LoginRequest request, {
    String? challenge,
    String? challengeNonce,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: request.toJson(),
        options: Options(
          headers: {
            if (challenge != null && challenge.isNotEmpty) 'X-Challenge': challenge,
            if (challengeNonce != null && challengeNonce.isNotEmpty)
              'X-Challenge-Nonce': challengeNonce,
          },
        ),
      );
      final envelope = ApiResponseHandler.instance.handleResponse<Map<String, dynamic>>(
        response,
        parser: (raw) => Map<String, dynamic>.from(raw as Map),
      );
      if (envelope.isError) {
        throw ApiException(
          message: envelope.displayMessage,
          statusCode: envelope.statusCode,
          errorCode: envelope.errorCode,
          validationErrors: envelope.errors,
        );
      }
      return AuthResponse(
        status: envelope.status,
        statusCode: envelope.statusCode,
        message: envelope.message,
        data: envelope.data != null ? AuthData.fromJson(envelope.data!) : null,
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<AuthResponse> refreshToken(TokenRefreshRequest request) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.refreshToken,
        data: request.toJson(),
      );
      final envelope = ApiResponseHandler.instance.handleResponse<Map<String, dynamic>>(
        response,
        parser: (raw) => Map<String, dynamic>.from(raw as Map),
      );
      if (envelope.isError) {
        throw ApiException(
          message: envelope.displayMessage,
          statusCode: envelope.statusCode,
          errorCode: envelope.errorCode,
          validationErrors: envelope.errors,
        );
      }
      return AuthResponse(
        status: envelope.status,
        statusCode: envelope.statusCode,
        message: envelope.message,
        data: envelope.data != null ? AuthData.fromJson(envelope.data!) : null,
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<ApiResponse<void>> logout() async {
    try {
      final response = await _dio.post(
        ApiEndpoints.logout,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      return ApiResponseHandler.instance.handleResponse<void>(response);
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<Map<String, dynamic>> sendOtp(
    OtpSendRequest request, {
    String? challenge,
    String? challengeNonce,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.sendOtp,
        data: request.toJson(),
        options: Options(
          headers: {
            if (challenge != null && challenge.isNotEmpty) 'X-Challenge': challenge,
            if (challengeNonce != null && challengeNonce.isNotEmpty)
              'X-Challenge-Nonce': challengeNonce,
          },
        ),
      );
      final envelope = ApiResponseHandler.instance.handleResponse<Map<String, dynamic>>(
        response,
        parser: (raw) => Map<String, dynamic>.from(raw as Map),
      );
      if (envelope.isError) {
        throw ApiException(
          message: envelope.displayMessage,
          statusCode: envelope.statusCode,
          errorCode: envelope.errorCode,
          validationErrors: envelope.errors,
        );
      }
      return {
        'status': envelope.status,
        'status_code': envelope.statusCode,
        'message': envelope.message,
        'data': envelope.data,
      };
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<AuthResponse> verifyOtp(
    OtpVerifyRequest request, {
    String? challenge,
    String? challengeNonce,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.verifyOtp,
        data: request.toJson(),
        options: Options(
          headers: {
            if (challenge != null && challenge.isNotEmpty) 'X-Challenge': challenge,
            if (challengeNonce != null && challengeNonce.isNotEmpty)
              'X-Challenge-Nonce': challengeNonce,
          },
        ),
      );
      final envelope = ApiResponseHandler.instance.handleResponse<Map<String, dynamic>>(
        response,
        parser: (raw) => Map<String, dynamic>.from(raw as Map),
      );
      if (envelope.isError) {
        throw ApiException(
          message: envelope.displayMessage,
          statusCode: envelope.statusCode,
          errorCode: envelope.errorCode,
          validationErrors: envelope.errors,
        );
      }
      return AuthResponse(
        status: envelope.status,
        statusCode: envelope.statusCode,
        message: envelope.message,
        data: envelope.data != null ? AuthData.fromJson(envelope.data!) : null,
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Future<Map<String, dynamic>> getChallenge() async {
    try {
      final response = await _dio.post(ApiEndpoints.challenge);
      return Map<String, dynamic>.from(response.data as Map);
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  /// Sign-up: Check if email, mobile, PAN or GSTIN is free (`POST /api/v1/register/check`).
  Future<Map<String, dynamic>> checkAvailability({
    required Map<String, dynamic> data,
    required String challenge,
    required String nonce,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.registerCheck,
        data: data,
        options: Options(
          headers: {
            'X-Challenge': challenge,
            'X-Challenge-Nonce': nonce,
          },
        ),
      );
      return _unwrapMapOrThrow(response);
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  /// Sign-up: GSTIN Lookup before login (`POST /api/v1/register/gstin-lookup`).
  Future<Map<String, dynamic>> lookupRegisterGstin({
    required String gstin,
    required String challenge,
    required String nonce,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.registerGstinLookup,
        data: {'gstin': gstin},
        options: Options(
          headers: {
            'X-Challenge': challenge,
            'X-Challenge-Nonce': nonce,
          },
        ),
      );
      return _unwrapMapOrThrow(response);
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  /// Authenticated GSTIN Lookup for any app form (`POST /api/v1/gstin/lookup`).
  Future<ApiResponse<GstinLookupData>> lookupAuthenticatedGstin(String gstin) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.gstinLookup,
        data: {'gstin': gstin.trim().toUpperCase()},
      );
      return ApiResponseHandler.instance.handleResponse<GstinLookupData>(
        response,
        parser: (raw) => GstinLookupData.fromJson(Map<String, dynamic>.from(raw as Map)),
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  /// Sign-up Step 1: Send WhatsApp OTP to mobile number (`POST /api/v1/register/otp/send`).
  Future<Map<String, dynamic>> sendRegisterOtp({
    required String mobile,
    required String challenge,
    required String nonce,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.registerOtpSend,
        data: {'mobile': mobile},
        options: Options(
          headers: {
            'X-Challenge': challenge,
            'X-Challenge-Nonce': nonce,
          },
        ),
      );
      return _unwrapMapOrThrow(response);
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  /// Sign-up Step 2: Verify WhatsApp OTP (`POST /api/v1/register/otp/verify`).
  Future<Map<String, dynamic>> verifyRegisterOtp({
    required String otpSessionToken,
    required String otp,
    required String challenge,
    required String nonce,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.registerOtpVerify,
        data: {
          'otp_session_token': otpSessionToken,
          'otp': otp,
        },
        options: Options(
          headers: {
            'X-Challenge': challenge,
            'X-Challenge-Nonce': nonce,
          },
        ),
      );
      return _unwrapMapOrThrow(response);
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  /// Sign-up Step 3: Create account (`POST /api/v1/register`, returns `201 Created`).
  Future<Map<String, dynamic>> register(
    Map<String, dynamic> data, {
    required String challenge,
    required String challengeNonce,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.register,
        data: data,
        options: Options(
          headers: {
            'X-Challenge': challenge,
            'X-Challenge-Nonce': challengeNonce,
          },
        ),
      );
      return _unwrapMapOrThrow(response);
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  /// Legacy helper for backward compatibility.
  Future<Map<String, dynamic>> verifyGstin(String gstin) async {
    final res = await lookupAuthenticatedGstin(gstin);
    return {
      'status': res.status,
      'status_code': res.statusCode,
      'message': res.message,
      'data': res.data?.toJson(),
    };
  }

  /// Authenticated current user (`GET /api/v1/auth/me`).
  Future<ApiResponse<User>> getMe() async {
    try {
      final response = await _dio.get(ApiEndpoints.me);
      return ApiResponseHandler.instance.handleResponse<User>(
        response,
        parser: (raw) {
          final map = Map<String, dynamic>.from(raw as Map);
          final userJson = map['user'] is Map
              ? Map<String, dynamic>.from(map['user'] as Map)
              : map;
          return User.fromJson(userJson);
        },
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  /// Authenticated company & FY/Branch context (`GET /api/v1/me/context`).
  Future<ApiResponse<CompanyContextModel>> getContext({
    required String financialYear,
    int? branchId,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.meContext,
        options: Options(
          headers: {
            'X-Financial-Year': financialYear,
            if (branchId != null) 'X-Branch-Id': branchId.toString(),
          },
        ),
      );
      return ApiResponseHandler.instance.handleResponse<CompanyContextModel>(
        response,
        parser: (raw) => CompanyContextModel.fromJson(Map<String, dynamic>.from(raw as Map)),
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }

  Map<String, dynamic> _unwrapMapOrThrow(Response<dynamic> response) {
    final parsed = ApiResponseHandler.instance.handleResponse<Map<String, dynamic>>(
      response,
      parser: (raw) => raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{},
    );
    if (parsed.isError) {
      throw ApiException(
        message: parsed.displayMessage,
        statusCode: parsed.statusCode,
        errorCode: parsed.errorCode,
        validationErrors: parsed.errors,
      );
    }
    return {
      'status': parsed.status,
      'status_code': parsed.statusCode,
      'message': parsed.message,
      'data': parsed.data,
    };
  }
}
