import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_code/core/network/api_client.dart';
import 'package:new_code/core/network/api_context_holder.dart';
import 'package:new_code/core/network/api_endpoints.dart';
import 'package:new_code/core/network/api_error_handler.dart';
import 'package:new_code/core/network/api_exception.dart';
import 'package:new_code/core/network/api_response.dart';
import 'package:new_code/core/network/models/party_api_models.dart';
import 'package:new_code/core/utils/api_logger.dart';
import 'package:new_code/features/auth/data/models/company_context_model.dart';
import 'package:new_code/features/customer/data/models/customer_model.dart';
import 'package:new_code/features/dashboard/data/models/dashboard_api_models.dart';
import 'package:new_code/features/lookups/data/models/lookup_models.dart';
import 'package:new_code/features/purchase/data/models/purchase_models.dart';

void main() {
  group('Core Singletons & Credentials', () {
    test('ApiClient, ApiResponseHandler, ApiErrorHandler, ApiLogger, ApiContextHolder are singletons', () {
      expect(identical(ApiClient(), ApiClient.instance), isTrue);
      expect(identical(ApiResponseHandler(), ApiResponseHandler.instance), isTrue);
      expect(identical(ApiErrorHandler(), ApiErrorHandler.instance), isTrue);
      expect(identical(ApiLogger(), ApiLogger.instance), isTrue);
      expect(identical(ApiContextHolder(), ApiContextHolder.instance), isTrue);
    });

    test('Apidog Prod Basic Auth token encodes Prod client credentials accurately', () {
      final expected = base64Encode(
        utf8.encode('${ApiEndpoints.defaultClientId}:${ApiEndpoints.defaultClientSecret}'),
      );
      expect(ApiEndpoints.basicAuthToken, expected);
    });

    test('ApiContextHolder normalizes FY and respects idempotency toggle', () {
      final ctx = ApiContextHolder.instance;
      ctx.setFinancialYear('FY 2025-26');
      ctx.setBranchId(42);
      final hDefault = ctx.buildContextHeaders(includeIdempotency: true);
      expect(hDefault['X-Financial-Year'], '2025-26');
      expect(hDefault['X-Branch-Id'], '42');
      expect(hDefault.containsKey('Idempotency-Key'), isFalse);

      ctx.enableIdempotencyHeaders = true;
      final h1 = ctx.buildContextHeaders(includeIdempotency: true);
      final h2 = ctx.buildContextHeaders(includeIdempotency: true);
      expect(h1['Idempotency-Key'], isNotEmpty);
      expect(h1['Idempotency-Key'], isNot(h2['Idempotency-Key']));
      ctx.enableIdempotencyHeaders = false;
      ctx.reset();
    });
  });

  group('Single-Class ApiLogger', () {
    test('logs request/response/error/fallback cleanly and redacts Authorization', () {
      final logs = <String>[];
      final logger = ApiLogger.instance
        ..enabled = true
        ..redactSensitiveHeaders = true
        ..customSink = logs.add;

      logger.logRequest(
        method: 'POST',
        path: ApiEndpoints.customers,
        headers: {'Authorization': 'Bearer super_secret_token_123456789'},
        data: {'first_name': 'Aarav'},
      );
      logger.logResponse(
        statusCode: 201,
        method: 'POST',
        path: ApiEndpoints.customers,
        durationMs: 85,
        data: {'status': 'success'},
      );
      logger.logError(
        statusCode: 422,
        method: 'POST',
        path: ApiEndpoints.customers,
        errorCode: 'VALIDATION_FAILED',
        message: 'GSTIN invalid',
      );
      logger.logFallback(operation: 'GET /api/v1/customers', reason: 'Offline');

      expect(logs.length, 4);
      expect(logs[0], contains('[API REQUEST] POST /api/v1/customers'));
      expect(logs[0], isNot(contains('super_secret_token_123456789')));
      expect(logs[1], contains('[API RESPONSE] 201 POST /api/v1/customers (85ms)'));
      expect(logs[2], contains('[API ERROR] 422 POST /api/v1/customers [VALIDATION_FAILED]'));
      expect(logs[3], contains('[API FALLBACK]'));

      logger.customSink = null;
    });
  });

  group('Singleton ApiErrorHandler & All HTTP Status Codes', () {
    final handler = ApiErrorHandler.instance;

    test('handles every HTTP status code and always prioritizes API message when present', () {
      const codes = [
        301, 400, 401, 402, 403, 404, 405, 406, 408, 409,
        410, 412, 413, 415, 422, 423, 429, 495, 499,
        500, 501, 502, 503, 504,
      ];

      for (final code in codes) {
        final fallback = handler.handleStatusCode(statusCode: code);
        expect(fallback.statusCode, code);
        expect(fallback.message, isNotEmpty);

        final withServerMsg = handler.handleStatusCode(
          statusCode: code,
          responseBody: {
            'status': 'error',
            'status_code': code,
            'code': 'CUSTOM_$code',
            'message': 'Server says $code',
            'errors': {
              if (code == 422) 'gstin': ['Invalid GSTIN checksum'],
            },
          },
        );
        expect(withServerMsg.statusCode, code);
        expect(withServerMsg.errorCode, 'CUSTOM_$code');
        expect(withServerMsg.message, 'Server says $code');
        if (code == 422) {
          expect(withServerMsg.validationErrors['gstin'], ['Invalid GSTIN checksum']);
          expect(withServerMsg.fieldError('gstin'), 'Invalid GSTIN checksum');
          expect(withServerMsg.displayMessage, contains('Invalid GSTIN checksum'));
        }
      }
    });

    test('maps every DioExceptionType cleanly', () {
      final opts = RequestOptions(path: '/test');
      expect(
        handler.handleDioException(DioException(requestOptions: opts, type: DioExceptionType.connectionTimeout)).statusCode,
        408,
      );
      expect(
        handler.handleDioException(DioException(requestOptions: opts, type: DioExceptionType.receiveTimeout)).statusCode,
        504,
      );
      expect(
        handler.handleDioException(DioException(requestOptions: opts, type: DioExceptionType.connectionError)).isNetworkError,
        isTrue,
      );
      expect(
        handler.handleDioException(DioException(requestOptions: opts, type: DioExceptionType.cancel)).statusCode,
        499,
      );
    });
  });

  group('Singleton ApiResponseHandler & Fallback Mechanism', () {
    final responseHandler = ApiResponseHandler.instance;

    test('parses 200 OK, 201 Created, 204 No Content and preserves API message', () {
      final req = RequestOptions(path: '/api/v1/customers');

      final res201 = responseHandler.handleResponse<String>(
        Response(
          requestOptions: req,
          statusCode: 201,
          data: {
            'status': 'success',
            'status_code': 201,
            'message': 'Customer created cleanly',
            'data': {'name': 'Acme'},
          },
        ),
        parser: (raw) => (raw as Map)['name'] as String,
      );
      expect(res201.isSuccess, isTrue);
      expect(res201.isCreated, isTrue);
      expect(res201.message, 'Customer created cleanly');
      expect(res201.data, 'Acme');

      final res204 = responseHandler.handleResponse<void>(
        Response(requestOptions: req, statusCode: 204),
      );
      expect(res204.isSuccess, isTrue);
      expect(res204.isNoContent, isTrue);
      expect(res204.message, isNotEmpty);
    });

    test('executeWithFallback uses fallback on network/503 but preserves 422 validation error', () async {
      final fallbackRes = await responseHandler.executeWithFallback<String>(
        operation: 'TEST_OFFLINE',
        remoteCall: () async => throw const ApiException(
          message: 'No internet',
          errorCode: 'NO_INTERNET',
          isNetworkError: true,
        ),
        fallbackProvider: () => 'cached_value',
        fallbackMessage: 'Served cached data',
      );
      expect(fallbackRes.isSuccess, isTrue);
      expect(fallbackRes.isFallback, isTrue);
      expect(fallbackRes.data, 'cached_value');
      expect(fallbackRes.message, 'Served cached data');

      final validationRes = await responseHandler.executeWithFallback<String>(
        operation: 'TEST_422',
        remoteCall: () async => throw const ApiException(
          statusCode: 422,
          errorCode: 'VALIDATION_FAILED',
          message: 'Validation failed',
          validationErrors: {
            'mobile': ['Mobile must be 10 digits'],
          },
        ),
        fallbackProvider: () => 'should_not_use',
      );
      expect(validationRes.isError, isTrue);
      expect(validationRes.isFallback, isFalse);
      expect(validationRes.statusCode, 422);
      expect(validationRes.displayMessage, contains('Mobile must be 10 digits'));
    });
  });

  group('Apidog Schema DTO Mapping', () {
    test('parses CompanyContextModel, Dashboard DTOs, Lookups, CustomerModel and VendorModel', () {
      final ctx = CompanyContextModel.fromJson({
        'user': {'id': 1, 'name': 'Jahir', 'email': 'j@gstsof.com', 'is_owner': true},
        'company': {'id': 2, 'name': 'GSTSOF Pvt Ltd', 'gstin': '27AAACT2727Q1ZW', 'e_invoice_enabled': true, 'e_way_bill_enabled': true},
        'gstins': [],
        'financial_years': ['2026-27'],
        'current_financial_year': '2026-27',
        'branches': [{'id': 0, 'name': 'All', 'is_default': true}],
        'current_branch_id': 0,
        'permissions': {'customers': ['view', 'add']},
        'plan': {'name': 'Pro', 'expiry_date': '2027-03-31', 'is_active': true, 'days_left': 90},
        'api_wallet': {'credits_left': 250},
      });
      expect(ctx.hasPermission('customers', 'add'), isTrue);
      expect(ctx.hasPermission('customers', 'delete'), isFalse);
      expect(ctx.apiCreditsLeft, 250);

      final chart = DashboardChartDto.fromJson({
        'range': '12m',
        'labels': ['Oct 2026', 'Nov 2026', 'Dec 2026', 'Jan 2027'],
        'sale': [1000000, 1500000, 2000000, 0],
        'purchase': [500000, 900000, 2500000, 0],
        'cn': [50000, 60000, 80000, 0],
        'gross_profit_loss': [
          {'value': 500000, 'percentage': 50.0, 'type': 'profit'},
          {'value': 600000, 'percentage': 40.0, 'type': 'profit'},
          {'value': -500000, 'percentage': -25.0, 'type': 'loss'},
          {'value': 0, 'percentage': 0, 'type': 'profit'},
        ],
      }).toPresentationData();
      expect(chart.detail.periodLabel, 'Dec 2026');
      expect(chart.detail.profitBadge, 'Loss 25.00%');
      expect(chart.salePoints[2], 0.8);

      final stateLookup = LookupStateItem.fromJson({
        'id': 27,
        'name': 'Maharashtra',
        'code': '27',
        'short_code': 'MH',
      });
      expect(stateLookup.shortCode, 'MH');

      final party = PartyListItemDto.fromJson({
        'id': 11,
        'display_name': 'Acme Corp',
        'company_name': 'Acme Industries',
        'name': 'Rohan',
        'gstin': '27AAACA1111A1Z1',
        'pan': 'AAACA1111A',
        'mobile': '9876543210',
        'email': 'info@acme.in',
        'gst_treatment': {'id': 1, 'name': 'Registered Business - Regular'},
        'state': {'id': 27, 'name': 'Maharashtra'},
        'status': 'active',
        'balance_due': 15000.5,
        'can': {'edit': true, 'delete': false, 'status': true},
      });
      final cust = CustomerModel.fromPartyListItem(party, 1);
      final vend = VendorModel.fromPartyListItem(party, 1);
      expect(cust.type, 'B2B');
      expect(cust.outstandingBalance, '₹ 15,000.50');
      expect(vend.totalPayable, '₹ 15,000.50');
    });
  });
}
