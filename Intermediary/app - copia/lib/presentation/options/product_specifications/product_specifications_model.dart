/// Modelo que representa las especificaciones de un producto,
/// incluyendo dimensiones, masa, precios y relaciones con otras entidades.
class ProductSpecificationsModel {
  final int? id;
  final int idProduct;
  final String description;
  final int idPackagingType;
  final int idUmDimension;
  final double valueLength;
  final double valueWidth;
  final double valueHeight;
  final int idUmMass;
  final double valueMass;
  final int idBrand;
  final int idColor;
  final int idCurrency;
  final double valuePrice;
  final int idMunicipality;
  final int? idEmpresa;

  /// Constructor principal que requiere todos los campos obligatorios.
  ProductSpecificationsModel({
    this.id,
    required this.idProduct,
    required this.description,
    required this.idPackagingType,
    required this.idUmDimension,
    required this.valueLength,
    required this.valueWidth,
    required this.valueHeight,
    required this.idUmMass,
    required this.valueMass,
    required this.idBrand,
    required this.idColor,
    required this.idCurrency,
    required this.valuePrice,
    required this.idMunicipality,
    this.idEmpresa,
  });

  /// Crea una instancia desde un JSON de la API,
  /// asignando valores por defecto cuando sea necesario para evitar nulos.
  factory ProductSpecificationsModel.fromJson(Map<String, dynamic> json) {
    return ProductSpecificationsModel(
      id: json['id'],
      idProduct: json['idProducto'] ?? 0,
      description: json['descripcion'] ?? '',
      idPackagingType: json['idTipoEmpaque'] ?? 0,
      idUmDimension: json['idUmDimension'] ?? 0,
      valueLength: (json['valorLargo'] as num).toDouble(),
      valueWidth: (json['valorAncho'] as num).toDouble(),
      valueHeight: (json['valorAlto'] as num).toDouble(),
      idUmMass: json['idUmMasa'] ?? 0,
      valueMass: (json['valorMasa'] as num).toDouble(),
      idBrand: json['idMarca'] ?? 0,
      idColor: json['idColor'] ?? 0,
      idCurrency: json['idMoneda'] ?? 0,
      valuePrice: (json['valorPrecio'] as num).toDouble(),
      idMunicipality: json['idMunicipio'] ?? 0,
      idEmpresa: json['idEmpresa'],
    );
  }

  /// Convierte el objeto a JSON para enviar a la API,
  /// incluyendo solo campos no nulos y usando claves esperadas.
  Map<String, dynamic> toJson() {
    return {
      'idProducto': idProduct,
      'descripcion': description,
      'idTipoEmpaque': idPackagingType,
      'idUmDimension': idUmDimension,
      'valorLargo': valueLength,
      'valorAncho': valueWidth,
      'valorAlto': valueHeight,
      'idUmMasa': idUmMass,
      'valorMasa': valueMass,
      'idMarca': idBrand,
      'idColor': idColor,
      'idMoneda': idCurrency,
      'valorPrecio': valuePrice,
      'idMunicipio': idMunicipality,
      if (id != null) 'id': id,
      if (idEmpresa != null) 'idEmpresa': idEmpresa,
    };
  }
}

/// Modelo básico que representa un producto.
class Product {
  final int id;
  final String codigo;
  final String nombreCorto;

  Product({required this.id, required this.codigo, required this.nombreCorto});

  /// Crea una instancia desde JSON.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(id: json['id'], codigo: json['codigo'], nombreCorto: json['nombreCorto']);
  }
}

/// Modelo que representa un tipo de empaque.
class PackagingType {
  final int id;
  final String codigo;
  final String descripcion;
  final int idMaterialType;

  PackagingType({required this.id, required this.codigo, required this.descripcion, required this.idMaterialType});

  /// Crea una instancia desde JSON.
  factory PackagingType.fromJson(Map<String, dynamic> json) {
    return PackagingType(id: json['id'], codigo: json['codigo'], descripcion: json['descripcion'], idMaterialType: json['idMaterialType']);
  }
}

/// Modelo para unidad de medida dimensional.
class MeasurementUnitDimension {
  final int id;
  final String codigo;
  final String descripcion;
  final String simbolo;

  MeasurementUnitDimension({required this.id, required this.codigo, required this.descripcion, required this.simbolo});

  /// Crea una instancia desde JSON.
  factory MeasurementUnitDimension.fromJson(Map<String, dynamic> json) {
    return MeasurementUnitDimension(id: json['id'], codigo: json['codigo'], descripcion: json['descripcion'], simbolo: json['simbolo']);
  }
}

/// Modelo para unidad de medida de masa.
class MeasurementUnitMass {
  final int id;
  final String codigo;
  final String descripcion;
  final String simbolo;

  MeasurementUnitMass({required this.id, required this.codigo, required this.descripcion, required this.simbolo});

  /// Crea una instancia desde JSON.
  factory MeasurementUnitMass.fromJson(Map<String, dynamic> json) {
    return MeasurementUnitMass(id: json['id'], codigo: json['codigo'], descripcion: json['descripcion'], simbolo: json['simbolo']);
  }
}

/// Modelo que representa una marca.
class Brand {
  final int id;
  final String codigo;
  final String descripcion;

  Brand({required this.id, required this.codigo, required this.descripcion});

  /// Crea una instancia desde JSON.
  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(id: json['id'], codigo: json['codigo'], descripcion: json['descripcion']);
  }
}

/// Modelo que representa un color.
class Color {
  final int id;
  final String codigo;
  final String descripcion;

  Color({required this.id, required this.codigo, required this.descripcion});

  /// Crea una instancia desde JSON.
  factory Color.fromJson(Map<String, dynamic> json) {
    return Color(id: json['id'], codigo: json['codigo'], descripcion: json['descripcion']);
  }
}

/// Modelo para moneda con sus atributos detallados.
class Currency {
  final int id;
  final String codigo;
  final String descripcion;
  final String codigoIso4217;
  final String simbolo;
  final String separadorMiles;
  final String separadorDecimales;
  final int cantidadDecimales;
  final String posicion;

  Currency({
    required this.id,
    required this.codigo,
    required this.descripcion,
    required this.codigoIso4217,
    required this.simbolo,
    required this.separadorMiles,
    required this.separadorDecimales,
    required this.cantidadDecimales,
    required this.posicion,
  });

  /// Crea una instancia desde JSON.
  factory Currency.fromJson(Map<String, dynamic> json) {
    return Currency(
      id: json['id'],
      codigo: json['codigo'],
      descripcion: json['descripcion'],
      codigoIso4217: json['codigoIso4217'],
      simbolo: json['simbolo'],
      separadorMiles: json['separadorMiles'],
      separadorDecimales: json['separadorDecimales'],
      cantidadDecimales: json['cantidadDecimales'],
      posicion: json['posicion'],
    );
  }
}
