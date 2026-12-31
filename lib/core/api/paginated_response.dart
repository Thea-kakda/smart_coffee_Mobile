import 'api_envelope.dart';

final class PaginationMeta {
  const PaginationMeta({
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.first,
    required this.last,
  });

  factory PaginationMeta.fromJson(ApiJsonObject json) {
    final page = json['page'];
    final size = json['size'];
    final totalElements = json['totalElements'];
    final totalPages = json['totalPages'];
    final first = json['first'];
    final last = json['last'];
    if (page is! int ||
        size is! int ||
        totalElements is! int ||
        totalPages is! int ||
        first is! bool ||
        last is! bool) {
      throw const FormatException('Invalid pagination metadata.');
    }
    return PaginationMeta(
      page: page,
      size: size,
      totalElements: totalElements,
      totalPages: totalPages,
      first: first,
      last: last,
    );
  }

  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool first;
  final bool last;
}

final class PaginatedResponse<T> {
  const PaginatedResponse({required this.items, required this.pagination});

  factory PaginatedResponse.fromJson(
    ApiJsonObject json, {
    required T Function(ApiJsonObject json) decodeItem,
  }) {
    final rawItems = json['items'];
    final rawPagination = json['pagination'];
    if (rawItems is! List<Object?>) {
      throw const FormatException('Expected items list in paginated response.');
    }
    final items = rawItems
        .map((item) => decodeItem(apiJsonObjectFromValue(item)))
        .toList(growable: false);
    final pagination = PaginationMeta.fromJson(
      apiJsonObjectFromValue(rawPagination),
    );
    return PaginatedResponse<T>(items: items, pagination: pagination);
  }

  final List<T> items;
  final PaginationMeta pagination;
}
