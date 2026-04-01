/// Modelo que representa los productos y sus atributos relacionados.
class SearchProductsModel {
  // Propiedades básicas de la empresa.
  final int companyId;
  final String companyIdentificationNumber;
  final String companyFullName;
  final String companyIdentificationTypeCode;
  final String companyIdentificationTypeDescription;

  // Propiedades del producto.
  final int productId;
  final String productCode;
  final String productNameShort;
  final String productNameLarge;

  // Propiedades relacionadas con el subgrupo y grupo del producto.
  final int productSubcategoryId;
  final String productSubcategoryCode;
  final String productSubcategoryDescription;
  final int productCategoryId;
  final String productCategoryCode;
  final String productCategoryDescription;

  // Información relacionada con la ficha del producto.
  final int productSpecificationId;
  final String productSpecificationDescription;

  // Propiedades de la marca y tipo de empaque y material.
  final String brandCode;
  final String brandDescription;
  final String packagingTypeCode;
  final String packagingTypeDescription;
  final String materialTypeCode;
  final String materialTypeDescription;

  // Propiedades de dimensiones y masa del producto.
  final String umDimensionCode;
  final String umDimensionDescription;
  final String umDimensionSymbol;
  final double heightValue;
  final double lengthValue;
  final double widthValue;
  final String umMassCode;
  final String umMassDescription;
  final String umMassSymbol;
  final double massValue;

  // Información de precios y moneda.
  final double priceValue;
  final String currencyCode;
  final String currencyDescription;
  final String currencySymbol;
  final String currencyIso4217Code;

  // Configuración de formato de números.
  final String currencyThousandsSeparator;
  final String currencyDecimalSeparator;
  final int currencyDecimalPlaces;
  final String currencySymbolPosition;

  // Propiedades de color (RGB) del producto.
  final String colorCode;
  final String colorDescription;
  final int red;
  final int green;
  final int blue;

  // Propiedades relacionadas con archivos adjuntos (Imagenes, archivos base64, etc.).
  final int imageId;
  final int imageFileTypeId;
  final String imageBase64;
  final String imageHash;
  final String imageName;
  final String imageExtension;
  final int location;

  // Propiedades relacionadas con la divisón administativa.
  final int idAdministrativeDivision;
  final String country;
  final String departmentDescription;
  final String municipalityDescription;

  // Constructor del modelo.
  SearchProductsModel({
    required this.companyId,
    required this.companyIdentificationNumber,
    required this.companyFullName,
    required this.companyIdentificationTypeCode,
    required this.companyIdentificationTypeDescription,
    required this.productId,
    required this.productCode,
    required this.productNameShort,
    required this.productNameLarge,
    required this.productSubcategoryId,
    required this.productSubcategoryCode,
    required this.productSubcategoryDescription,
    required this.productCategoryId,
    required this.productCategoryCode,
    required this.productCategoryDescription,
    required this.productSpecificationId,
    required this.productSpecificationDescription,
    required this.brandCode,
    required this.brandDescription,
    required this.packagingTypeCode,
    required this.packagingTypeDescription,
    required this.materialTypeCode,
    required this.materialTypeDescription,
    required this.umDimensionCode,
    required this.umDimensionDescription,
    required this.umDimensionSymbol,
    required this.heightValue,
    required this.lengthValue,
    required this.widthValue,
    required this.umMassCode,
    required this.umMassDescription,
    required this.umMassSymbol,
    required this.massValue,
    required this.priceValue,
    required this.currencyCode,
    required this.currencyDescription,
    required this.currencySymbol,
    required this.currencyIso4217Code,
    required this.currencyThousandsSeparator,
    required this.currencyDecimalSeparator,
    required this.currencyDecimalPlaces,
    required this.currencySymbolPosition,
    required this.colorCode,
    required this.colorDescription,
    required this.red,
    required this.green,
    required this.blue,
    required this.imageId,
    required this.imageFileTypeId,
    required this.imageBase64,
    required this.imageHash,
    required this.imageName,
    required this.imageExtension,
    required this.location,
    required this.idAdministrativeDivision,
    required this.country,
    required this.departmentDescription,
    required this.municipalityDescription,
  });

  /// Método que convierte un JSON a un objeto de tipo `SearchProductsModel`.
  factory SearchProductsModel.fromJson(Map<String, dynamic> json) {
    return SearchProductsModel(
      companyId: json['empresaId'] ?? 0,
      companyIdentificationNumber: json['empresaIdentificacion'] ?? '',
      companyFullName: json['empresaNombre'] ?? '',
      companyIdentificationTypeCode: json['tipoIdentificacionCodigo'] ?? '',
      companyIdentificationTypeDescription: json['tipoIdentificacionDescripcion'] ?? '',
      productId: json['productoId'] ?? 0,
      productCode: json['productoCodigo'] ?? '',
      productNameShort: json['productoNombreCorto'] ?? '',
      productNameLarge: json['productoNombreLargo'] ?? '',
      productSubcategoryId: json['subgrupoId'] ?? 0,
      productSubcategoryCode: json['subgrupoCodigo'] ?? '',
      productSubcategoryDescription: json['subgrupoDescripcion'] ?? '',
      productCategoryId: json['grupoId'] ?? 0,
      productCategoryCode: json['grupoCodigo'] ?? '',
      productCategoryDescription: json['grupoDescripcion'] ?? '',
      productSpecificationId: json['fichaId'] ?? 0,
      productSpecificationDescription: json['fichaDescripcion'] ?? '',
      brandCode: json['marcaCodigo'] ?? '',
      brandDescription: json['marcaDescripcion'] ?? '',
      packagingTypeCode: json['tipoEmpaqueCodigo'] ?? '',
      packagingTypeDescription: json['tipoEmpaqueDescripcion'] ?? '',
      materialTypeCode: json['tipoMaterialCodigo'] ?? '',
      materialTypeDescription: json['tipoMaterialDescripcion'] ?? '',
      umDimensionCode: json['umDimensionCodigo'] ?? '',
      umDimensionDescription: json['umDimensionDescripcion'] ?? '',
      umDimensionSymbol: json['umDimensionSimbolo'] ?? '',
      heightValue: (json['valorAlto'] as num?)?.toDouble() ?? 0.0,
      lengthValue: (json['valorLargo'] as num?)?.toDouble() ?? 0.0,
      widthValue: (json['valorAncho'] as num?)?.toDouble() ?? 0.0,
      umMassCode: json['umMasaCodigo'] ?? '',
      umMassDescription: json['umMasaDescripcion'] ?? '',
      umMassSymbol: json['umMasaSimbolo'] ?? '',
      massValue: (json['valorMasa'] as num?)?.toDouble() ?? 0.0,
      priceValue: (json['valorPrecio'] as num?)?.toDouble() ?? 0.0,
      currencyCode: json['monedaCodigo'] ?? '',
      currencyDescription: json['monedaDescripcion'] ?? '',
      currencySymbol: json['monedaSimbolo'] ?? '',
      currencyIso4217Code: json['monedaCodigoIso4217'] ?? '',
      currencyThousandsSeparator: json['separadorMiles'] ?? '',
      currencyDecimalSeparator: json['separadorDecimales'] ?? '',
      currencyDecimalPlaces: json['cantidadDecimales'] ?? '',
      currencySymbolPosition: json['posicion'] ?? '',
      colorCode: json['colorCodigo'] ?? '',
      colorDescription: json['colorDescripcion'] ?? '',
      red: json['rojo'] ?? 0,
      green: json['verde'] ?? 0,
      blue: json['azul'] ?? 0,
      imageId: json['imagenId'] ?? 0,
      imageFileTypeId: json['imagenIdTipoArchivo'] ?? 0,
      imageBase64: json['imagenBase64'] ?? '',
      imageHash: json['imagenHash'] ?? '',
      imageName: json['imagenNombre'] ?? '',
      imageExtension: json['imagenExtension'] ?? '',
      location: json['imagenUbicacion'] ?? 0,
      idAdministrativeDivision: json['idAdministrativeDivision'] ?? 0,
      country: json['country'] ?? '',
      departmentDescription: json['descripcionDepartamento'] ?? '',
      municipalityDescription: json['descripcionMunicipio'] ?? '',
    );
  }

  /// Método que convierte el objeto a un mapa en formato JSON.
  Map<String, dynamic> toJson() {
    return {
      'empresaId': companyId,
      'empresaIdentificacion': companyIdentificationNumber,
      'empresaNombre': companyFullName,
      'tipoIdentificacionCodigo': companyIdentificationTypeCode,
      'tipoIdentificacionDescripcion': companyIdentificationTypeDescription,
      'productoId': productId,
      'productoCodigo': productCode,
      'productoNombreCorto': productNameShort,
      'productoNombreLargo': productNameLarge,
      'subgrupoId': productSubcategoryId,
      'subgrupoCodigo': productSubcategoryCode,
      'subgrupoDescripcion': productSubcategoryDescription,
      'grupoId': productCategoryId,
      'grupoCodigo': productCategoryCode,
      'grupoDescripcion': productCategoryDescription,
      'fichaId': productSpecificationId,
      'fichaDescripcion': productSpecificationDescription,
      'marcaCodigo': brandCode,
      'marcaDescripcion': brandDescription,
      'tipoEmpaqueCodigo': packagingTypeCode,
      'tipoEmpaqueDescripcion': packagingTypeDescription,
      'tipoMaterialCodigo': materialTypeCode,
      'tipoMaterialDescripcion': materialTypeDescription,
      'umDimensionCodigo': umDimensionCode,
      'umDimensionDescripcion': umDimensionDescription,
      'umDimensionSimbolo': umDimensionSymbol,
      'valorAlto': heightValue,
      'valorLargo': lengthValue,
      'valorAncho': widthValue,
      'umMasaCodigo': umMassCode,
      'umMasaDescripcion': umMassDescription,
      'umMasaSimbolo': umMassSymbol,
      'valorMasa': massValue,
      'valorPrecio': priceValue,
      'monedaCodigo': currencyCode,
      'monedaDescripcion': currencyDescription,
      'monedaSimbolo': currencySymbol,
      'monedaCodigoIso4217': currencyIso4217Code,
      'separadorMiles': currencyThousandsSeparator,
      'separadorDecimales': currencyDecimalSeparator,
      'cantidadDecimales': currencyDecimalPlaces,
      'colorCodigo': colorCode,
      'colorDescripcion': colorDescription,
      'rojo': red,
      'verde': green,
      'azul': blue,
      'imagenId': imageId,
      'imagenIdTipoArchivo': imageFileTypeId,
      'imagenBase64': imageBase64,
      'imagenHash': imageHash,
      'imagenNombre': imageName,
      'imagenExtension': imageExtension,
      'imagenUbicacion': location,
      'idAdministrativeDivision': idAdministrativeDivision,
      'country': country,
      'descripcionDepartamento': departmentDescription,
      'descripcionMunicipio': municipalityDescription,
    };
  }
}
