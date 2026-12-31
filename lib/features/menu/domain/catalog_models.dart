import '../../../core/api/api_envelope.dart';

double _requiredDouble(ApiJsonObject json, String key) {
  final value = json[key];
  if (value is num) {
    return value.toDouble();
  }
  throw FormatException('Expected a number for $key.');
}

int _requiredInt(ApiJsonObject json, String key) {
  final value = json[key];
  if (value is int) {
    return value;
  }
  throw FormatException('Expected an int for $key.');
}

int? _optionalInt(ApiJsonObject json, String key) {
  final value = json[key];
  if (value == null) {
    return null;
  }
  if (value is int) {
    return value;
  }
  throw FormatException('Expected an int for $key.');
}

List<String> _stringList(ApiJsonObject json, String key) {
  final value = json[key];
  if (value == null) {
    return const [];
  }
  if (value is! List<Object?>) {
    throw FormatException('Expected a list of strings for $key.');
  }
  return value
      .map((item) {
        if (item is! String) {
          throw FormatException('Expected string item in $key.');
        }
        return item;
      })
      .toList(growable: false);
}

final class CategoryResponse {
  const CategoryResponse({
    required this.categoryId,
    this.parentCategoryId,
    required this.code,
    required this.name,
    this.description,
    this.imageUrl,
    required this.displayOrder,
  });

  factory CategoryResponse.fromJson(ApiJsonObject json) {
    return CategoryResponse(
      categoryId: requiredApiString(json, 'categoryId'),
      parentCategoryId: optionalApiString(json, 'parentCategoryId'),
      code: requiredApiString(json, 'code'),
      name: requiredApiString(json, 'name'),
      description: optionalApiString(json, 'description'),
      imageUrl: optionalApiString(json, 'imageUrl'),
      displayOrder: _requiredInt(json, 'displayOrder'),
    );
  }

  final String categoryId;
  final String? parentCategoryId;
  final String code;
  final String name;
  final String? description;
  final String? imageUrl;
  final int displayOrder;
}

final class ProductSummaryResponse {
  const ProductSummaryResponse({
    required this.productId,
    required this.productCode,
    required this.categoryId,
    required this.categoryName,
    required this.name,
    this.description,
    this.imageUrl,
    required this.price,
    required this.currencyCode,
    required this.available,
    required this.preparationMinutes,
    required this.customizable,
    required this.visible,
    required this.orderable,
    required this.inStock,
    this.manualState,
    this.reasonCodes = const [],
  });

  factory ProductSummaryResponse.fromJson(ApiJsonObject json) {
    return ProductSummaryResponse(
      productId: requiredApiString(json, 'productId'),
      productCode: requiredApiString(json, 'productCode'),
      categoryId: requiredApiString(json, 'categoryId'),
      categoryName: requiredApiString(json, 'categoryName'),
      name: requiredApiString(json, 'name'),
      description: optionalApiString(json, 'description'),
      imageUrl: optionalApiString(json, 'imageUrl'),
      price: _requiredDouble(json, 'price'),
      currencyCode: requiredApiString(json, 'currencyCode'),
      available: requiredApiBool(json, 'available'),
      preparationMinutes: _requiredInt(json, 'preparationMinutes'),
      customizable: requiredApiBool(json, 'customizable'),
      visible: requiredApiBool(json, 'visible'),
      orderable: requiredApiBool(json, 'orderable'),
      inStock: requiredApiBool(json, 'inStock'),
      manualState: optionalApiString(json, 'manualState'),
      reasonCodes: _stringList(json, 'reasonCodes'),
    );
  }

  final String productId;
  final String productCode;
  final String categoryId;
  final String categoryName;
  final String name;
  final String? description;
  final String? imageUrl;
  final double price;
  final String currencyCode;
  final bool available;
  final int preparationMinutes;
  final bool customizable;
  final bool visible;
  final bool orderable;
  final bool inStock;
  final String? manualState;
  final List<String> reasonCodes;
}

final class CustomizationOptionResponse {
  const CustomizationOptionResponse({
    required this.optionId,
    required this.code,
    required this.name,
    required this.additionalPrice,
    required this.available,
    required this.isDefault,
  });

  factory CustomizationOptionResponse.fromJson(ApiJsonObject json) {
    return CustomizationOptionResponse(
      optionId: requiredApiString(json, 'optionId'),
      code: requiredApiString(json, 'code'),
      name: requiredApiString(json, 'name'),
      additionalPrice: _requiredDouble(json, 'additionalPrice'),
      available: requiredApiBool(json, 'available'),
      isDefault: requiredApiBool(json, 'isDefault'),
    );
  }

  final String optionId;
  final String code;
  final String name;
  final double additionalPrice;
  final bool available;
  final bool isDefault;
}

final class CustomizationGroupResponse {
  const CustomizationGroupResponse({
    required this.groupId,
    required this.code,
    required this.name,
    required this.selectionType,
    required this.required,
    required this.minimumSelections,
    this.maximumSelections,
    required this.options,
    this.defaultOptionId,
  });

  factory CustomizationGroupResponse.fromJson(ApiJsonObject json) {
    final rawOptions = json['options'];
    if (rawOptions is! List<Object?>) {
      throw const FormatException('Expected options list.');
    }
    return CustomizationGroupResponse(
      groupId: requiredApiString(json, 'groupId'),
      code: requiredApiString(json, 'code'),
      name: requiredApiString(json, 'name'),
      selectionType: requiredApiString(json, 'selectionType'),
      required: requiredApiBool(json, 'required'),
      minimumSelections: _requiredInt(json, 'minimumSelections'),
      maximumSelections: _optionalInt(json, 'maximumSelections'),
      options: rawOptions
          .map(
            (item) =>
                CustomizationOptionResponse.fromJson(apiJsonObjectFromValue(item)),
          )
          .toList(growable: false),
      defaultOptionId: optionalApiString(json, 'defaultOptionId'),
    );
  }

  final String groupId;
  final String code;
  final String name;
  final String selectionType;
  final bool required;
  final int minimumSelections;
  final int? maximumSelections;
  final List<CustomizationOptionResponse> options;
  final String? defaultOptionId;
}

final class CatalogVariantResponse {
  const CatalogVariantResponse({
    required this.variantId,
    required this.code,
    required this.name,
    required this.price,
    required this.currencyCode,
    required this.active,
    required this.orderable,
    required this.inStock,
    this.reasonCodes = const [],
  });

  factory CatalogVariantResponse.fromJson(ApiJsonObject json) {
    return CatalogVariantResponse(
      variantId: requiredApiString(json, 'variantId'),
      code: requiredApiString(json, 'code'),
      name: requiredApiString(json, 'name'),
      price: _requiredDouble(json, 'price'),
      currencyCode: requiredApiString(json, 'currencyCode'),
      active: requiredApiBool(json, 'active'),
      orderable: requiredApiBool(json, 'orderable'),
      inStock: requiredApiBool(json, 'inStock'),
      reasonCodes: _stringList(json, 'reasonCodes'),
    );
  }

  final String variantId;
  final String code;
  final String name;
  final double price;
  final String currencyCode;
  final bool active;
  final bool orderable;
  final bool inStock;
  final List<String> reasonCodes;
}

final class CatalogOptionValueResponse {
  const CatalogOptionValueResponse({
    required this.optionId,
    required this.code,
    required this.name,
    required this.priceDelta,
    required this.selectable,
    required this.available,
    this.reasonCodes = const [],
  });

  factory CatalogOptionValueResponse.fromJson(ApiJsonObject json) {
    return CatalogOptionValueResponse(
      optionId: requiredApiString(json, 'optionId'),
      code: requiredApiString(json, 'code'),
      name: requiredApiString(json, 'name'),
      priceDelta: _requiredDouble(json, 'priceDelta'),
      selectable: requiredApiBool(json, 'selectable'),
      available: requiredApiBool(json, 'available'),
      reasonCodes: _stringList(json, 'reasonCodes'),
    );
  }

  final String optionId;
  final String code;
  final String name;
  final double priceDelta;
  final bool selectable;
  final bool available;
  final List<String> reasonCodes;
}

final class CatalogOptionGroupResponse {
  const CatalogOptionGroupResponse({
    required this.groupId,
    required this.code,
    required this.name,
    required this.required,
    required this.selectionType,
    required this.minimumSelections,
    this.maximumSelections,
    required this.atLeastOneValidSelection,
    required this.values,
  });

  factory CatalogOptionGroupResponse.fromJson(ApiJsonObject json) {
    final rawValues = json['values'];
    if (rawValues is! List<Object?>) {
      throw const FormatException('Expected values list.');
    }
    return CatalogOptionGroupResponse(
      groupId: requiredApiString(json, 'groupId'),
      code: requiredApiString(json, 'code'),
      name: requiredApiString(json, 'name'),
      required: requiredApiBool(json, 'required'),
      selectionType: requiredApiString(json, 'selectionType'),
      minimumSelections: _requiredInt(json, 'minimumSelections'),
      maximumSelections: _optionalInt(json, 'maximumSelections'),
      atLeastOneValidSelection:
          requiredApiBool(json, 'atLeastOneValidSelection'),
      values: rawValues
          .map(
            (item) =>
                CatalogOptionValueResponse.fromJson(apiJsonObjectFromValue(item)),
          )
          .toList(growable: false),
    );
  }

  final String groupId;
  final String code;
  final String name;
  final bool required;
  final String selectionType;
  final int minimumSelections;
  final int? maximumSelections;
  final bool atLeastOneValidSelection;
  final List<CatalogOptionValueResponse> values;
}

final class ProductDetailsResponse {
  const ProductDetailsResponse({
    required this.productId,
    required this.productCode,
    required this.categoryId,
    required this.categoryName,
    required this.name,
    this.description,
    this.imageUrl,
    required this.price,
    required this.currencyCode,
    required this.available,
    required this.preparationMinutes,
    this.customizationGroups = const [],
    required this.visible,
    required this.orderable,
    required this.inStock,
    this.manualState,
    this.reasonCodes = const [],
    this.variants = const [],
    this.optionAvailability = const [],
  });

  factory ProductDetailsResponse.fromJson(ApiJsonObject json) {
    final rawGroups = json['customizationGroups'];
    final rawVariants = json['variants'];
    final rawOptionGroups = json['optionAvailability'];
    return ProductDetailsResponse(
      productId: requiredApiString(json, 'productId'),
      productCode: requiredApiString(json, 'productCode'),
      categoryId: requiredApiString(json, 'categoryId'),
      categoryName: requiredApiString(json, 'categoryName'),
      name: requiredApiString(json, 'name'),
      description: optionalApiString(json, 'description'),
      imageUrl: optionalApiString(json, 'imageUrl'),
      price: _requiredDouble(json, 'price'),
      currencyCode: requiredApiString(json, 'currencyCode'),
      available: requiredApiBool(json, 'available'),
      preparationMinutes: _requiredInt(json, 'preparationMinutes'),
      customizationGroups:
          rawGroups is List<Object?>
              ? rawGroups
                  .map(
                    (item) => CustomizationGroupResponse.fromJson(
                      apiJsonObjectFromValue(item),
                    ),
                  )
                  .toList(growable: false)
              : const [],
      visible: requiredApiBool(json, 'visible'),
      orderable: requiredApiBool(json, 'orderable'),
      inStock: requiredApiBool(json, 'inStock'),
      manualState: optionalApiString(json, 'manualState'),
      reasonCodes: _stringList(json, 'reasonCodes'),
      variants:
          rawVariants is List<Object?>
              ? rawVariants
                  .map(
                    (item) => CatalogVariantResponse.fromJson(
                      apiJsonObjectFromValue(item),
                    ),
                  )
                  .toList(growable: false)
              : const [],
      optionAvailability:
          rawOptionGroups is List<Object?>
              ? rawOptionGroups
                  .map(
                    (item) => CatalogOptionGroupResponse.fromJson(
                      apiJsonObjectFromValue(item),
                    ),
                  )
                  .toList(growable: false)
              : const [],
    );
  }

  final String productId;
  final String productCode;
  final String categoryId;
  final String categoryName;
  final String name;
  final String? description;
  final String? imageUrl;
  final double price;
  final String currencyCode;
  final bool available;
  final int preparationMinutes;
  final List<CustomizationGroupResponse> customizationGroups;
  final bool visible;
  final bool orderable;
  final bool inStock;
  final String? manualState;
  final List<String> reasonCodes;
  final List<CatalogVariantResponse> variants;
  final List<CatalogOptionGroupResponse> optionAvailability;
}
