import 'package:dio/dio.dart';

final class ApiHealth {
  const ApiHealth({required this.name, required this.version});

  final String name;
  final String version;

  factory ApiHealth.fromJson(Object? json) {
    if (json is! Map<String, dynamic> ||
        json['data'] is! Map<String, dynamic>) {
      throw const FormatException('Invalid health response.');
    }
    final data = json['data'] as Map<String, dynamic>;
    final name = data['name'];
    final version = data['api_version'];
    if (name is! String || version != 'v1' || data['status'] != 'ok') {
      throw const FormatException('Unexpected API status.');
    }
    return ApiHealth(name: name, version: version as String);
  }
}

final class ApiHealthService {
  const ApiHealthService(this._client);

  final Dio _client;

  Future<ApiHealth> check({CancelToken? cancelToken}) async {
    final response = await _client.get<Object?>(
      'status',
      cancelToken: cancelToken,
    );
    return ApiHealth.fromJson(response.data);
  }
}
