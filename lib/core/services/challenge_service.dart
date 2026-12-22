import 'dart:convert';
import 'dart:isolate';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import '../network/api_error_handler.dart';
import '../network/api_exception.dart';
import '../network/api_response.dart';
import '../utils/api_logger.dart';

/// Top-level solver function executing inside [Isolate.run] off the main UI thread.
/// Finds the first nonce 0, 1, 2, ... for which SHA-256(challenge + nonce) starts with `difficulty` zero bits.
int _solveChallengeWorker(Map<String, dynamic> args) {
  final challenge = args['challenge'] as String;
  final difficulty = args['difficulty'] as int;

  for (var nonce = 0; ; nonce++) {
    final hash = sha256.convert(utf8.encode('$challenge$nonce')).bytes;
    var bits = 0;
    for (final byte in hash) {
      if (byte == 0) {
        bits += 8;
        continue;
      }
      bits += 8 - byte.bitLength;
      break;
    }
    if (bits >= difficulty) return nonce;
  }
}

/// Solved Proof-of-Work challenge headers required on unauthenticated Auth & Sign-up endpoints.
class ChallengeSolution {
  final String challenge;
  final String nonce;

  const ChallengeSolution({
    required this.challenge,
    required this.nonce,
  });

  Map<String, String> toHeaders() => {
        'X-Challenge': challenge,
        'X-Challenge-Nonce': nonce,
      };
}

/// Singleton service managing GSTSOF Proof-of-Work Bot Check challenges.
class ChallengeService {
  static final ChallengeService _instance = ChallengeService._internal();
  factory ChallengeService() => _instance;

  final Dio _dio = ApiClient().dio;

  ChallengeService._internal();

  /// Requests a fresh challenge from `/api/v1/auth/challenge` and solves it in a background Isolate.
  Future<ChallengeSolution> getSolvedChallenge() async {
    try {
      final stopwatch = Stopwatch()..start();
      final response = await _dio.post(ApiEndpoints.challenge);

      final parsed = ApiResponseHandler.instance.handleResponse<Map<String, dynamic>>(
        response,
        parser: (raw) => Map<String, dynamic>.from(raw as Map),
      );

      if (parsed.isError || parsed.data == null) {
        throw ApiException(
          message: parsed.message,
          statusCode: parsed.statusCode,
          errorCode: parsed.errorCode,
        );
      }

      final data = parsed.data!;
      final challenge = data['challenge'] as String;
      final difficulty = (data['difficulty'] as num?)?.toInt() ?? 18;

      final nonce = await Isolate.run(
        () => _solveChallengeWorker({
          'challenge': challenge,
          'difficulty': difficulty,
        }),
      );

      stopwatch.stop();
      ApiLogger.instance.logInfo(
        'Challenge solved in ${stopwatch.elapsedMilliseconds}ms (nonce=$nonce, difficulty=$difficulty)',
        tag: 'CHALLENGE',
      );

      return ChallengeSolution(
        challenge: challenge,
        nonce: nonce.toString(),
      );
    } catch (e) {
      throw ApiErrorHandler.instance.handleError(e);
    }
  }
}
