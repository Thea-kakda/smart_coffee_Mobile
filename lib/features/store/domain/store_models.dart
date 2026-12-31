import '../../../core/api/api_envelope.dart';

final class StoreResponse {
  const StoreResponse({
    required this.storeId,
    required this.storeCode,
    required this.storeName,
    this.address,
    this.phone,
    this.timezone,
    this.defaultCurrency,
    this.defaultLanguage,
    required this.open,
    required this.active,
  });

  factory StoreResponse.fromJson(ApiJsonObject json) {
    return StoreResponse(
      storeId: requiredApiString(json, 'storeId'),
      storeCode: requiredApiString(json, 'storeCode'),
      storeName: requiredApiString(json, 'storeName'),
      address: optionalApiString(json, 'address'),
      phone: optionalApiString(json, 'phone'),
      timezone: optionalApiString(json, 'timezone'),
      defaultCurrency: optionalApiString(json, 'defaultCurrency'),
      defaultLanguage: optionalApiString(json, 'defaultLanguage'),
      open: requiredApiBool(json, 'open'),
      active: requiredApiBool(json, 'active'),
    );
  }

  final String storeId;
  final String storeCode;
  final String storeName;
  final String? address;
  final String? phone;
  final String? timezone;
  final String? defaultCurrency;
  final String? defaultLanguage;
  final bool open;
  final bool active;
}
