import 'package:anime_app/core/cache/cached_query.dart';
import 'package:anime_app/core/cache/public_cache.dart';
import 'package:anime_app/core/network/api_gateway.dart';
import 'package:anime_app/features/catalog/data/catalog_repository.dart';
import 'package:anime_app/features/catalog/domain/catalog_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'typed search uses real filters and does not persist the query',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1/'));
      addTearDown(dio.close);
      final cache = MemoryPublicCache();
      final requests = <RequestOptions>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            requests.add(request);
            handler.resolve(
              Response(
                requestOptions: request,
                data: {
                  'data': [],
                  'current_page': 1,
                  'last_page': 1,
                  'total': 0,
                },
              ),
            );
          },
        ),
      );
      final repo = CatalogRepository(ApiGateway(dio), CachedQuery(cache));
      const filter = CatalogFilter(
        query: 'cultivation',
        genre: 'fantasy',
        status: 'ongoing',
        type: 'series',
      );
      await repo.animes(filter, cancelToken: CancelToken());
      await repo.animes(filter, cancelToken: CancelToken());
      expect(requests.length, 2);
      expect(requests.first.queryParameters, filter.toQuery(1));
      expect(requests.first.path, 'animes');
      expect(
        await cache.read(
          'animes|{"page":1,"per_page":20,"q":"cultivation","genre":"fantasy","status":"ongoing","type":"series"}',
        ),
        isNull,
      );
    },
  );
}
