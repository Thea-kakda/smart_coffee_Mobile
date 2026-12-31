import '../../../core/api/api_envelope.dart';

final class CustomerProfileResponse {
  const CustomerProfileResponse({
    required this.customerId,
    required this.userId,
    required this.marketingOptIn,
    this.preferredStoreId,
    this.loyaltyNumber,
    this.birthDate,
  });

  factory CustomerProfileResponse.fromJson(ApiJsonObject json) =>
      CustomerProfileResponse(
        customerId: requiredApiString(json, 'customerId'),
        userId: requiredApiString(json, 'userId'),
        preferredStoreId: optionalApiString(json, 'preferredStoreId'),
        loyaltyNumber: optionalApiString(json, 'loyaltyNumber'),
        birthDate: _optionalIsoDate(json, 'birthDate'),
        marketingOptIn: requiredApiBool(json, 'marketingOptIn'),
      );

  final String customerId;
  final String userId;
  final String? preferredStoreId;
  final String? loyaltyNumber;
  final String? birthDate;
  final bool marketingOptIn;

  ApiJsonObject toJson() => {
    'customerId': customerId,
    'userId': userId,
    'preferredStoreId': preferredStoreId,
    'loyaltyNumber': loyaltyNumber,
    'birthDate': birthDate,
    'marketingOptIn': marketingOptIn,
  };

  static String? _optionalIsoDate(ApiJsonObject json, String key) {
    final value = optionalApiString(json, key);
    if (value == null) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) {
      throw FormatException('Expected ISO date yyyy-MM-dd for $key.');
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      throw FormatException('Invalid calendar date for $key.');
    }
    return value;
  }
}

final class UpdateUserProfileRequest {
  const UpdateUserProfileRequest({
    this.fullName,
    this.phone,
    this.preferredLanguage,
  });

  static final RegExp phonePattern = RegExp(r'^\+855\d{8,9}$');
  static const int maxFullNameLength = 150;

  final String? fullName;
  final String? phone;
  final String? preferredLanguage;

  static bool isValidFullName(String value) =>
      value.trim().isNotEmpty && value.length <= maxFullNameLength;

  static bool isValidPhone(String value) =>
      value.isEmpty || phonePattern.hasMatch(value);

  ApiJsonObject toJson() {
    return <String, Object?>{
      if (fullName != null) 'fullName': fullName,
      if (phone != null) 'phone': phone,
      if (preferredLanguage != null) 'preferredLanguage': preferredLanguage,
    };
  }
}

final class UpdateCustomerProfileRequest {
  const UpdateCustomerProfileRequest({
    required this.marketingOptIn,
    this.preferredStoreId,
    this.birthDate,
  });

  final String? preferredStoreId;
  final String? birthDate;
  final bool marketingOptIn;

  ApiJsonObject toJson() => {
    'preferredStoreId': preferredStoreId,
    'birthDate': birthDate,
    'marketingOptIn': marketingOptIn,
  };
}
