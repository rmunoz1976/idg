/// Modelo que representa los productos dentro del sistema,
/// contiene información como el código, nombres (corto y largo),
/// y la referencia a la subcategoría de producto a la que pertenece.
class ProductsModel {
  final int? id;
  final String code;
  final String nameShort;
  final String nameLarge;
  final int idProductSubCategories;
  final int? idEmpresa;

  /// Constructor principal para los productos
  ProductsModel({
    this.id,
    required this.code,
    required this.nameShort,
    required this.nameLarge,
    required this.idProductSubCategories,
    this.idEmpresa,
  });

  /// Constructor que transforma un JSON de la API en un objeto Dart.
  factory ProductsModel.fromJson(Map<String, dynamic> json) {
    return ProductsModel(
      id: json['id'],
      code: json['codigo'] ?? '', // Valor por defecto si es null
      nameShort: json['nombreCorto'] ?? '', // Valor por defecto si es null
      nameLarge: json['nombreLargo'] ?? '', // Valor por defecto si es null
      idProductSubCategories: json['idSubgrupoProducto'] ?? 0, // Valor por defecto si es null
      idEmpresa: json['idEmpresa'],
    );
  }

  /// Convierte el objeto a JSON para enviarlo a la API.
  /// Incluye campos condicionales (solo si no son null).
  Map<String, dynamic> toJson() {
    return {
      'codigo': code,
      'nombreCorto': nameShort,
      'nombreLargo': nameLarge,
      'idSubgrupoProducto': idProductSubCategories,
      if (id != null) 'id': id, // Solo incluye el campo 'id' si no es null
      if (idEmpresa != null) 'idEmpresa': idEmpresa, // Solo incluye el campo 'idEmpresa' si no es null
    };
  }
}
