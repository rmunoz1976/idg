/// Modelo que representa una subcategoría de productos,
/// que contiene un código, descripción, y referencia a una categoría de producto.
class ProductSubcategoriesModel {
  final int? id;
  final String code;
  final String description;
  final int idProductCategories;
  final int? idEmpresa;

  /// Constructor principal para la subcategoría de productos
  ProductSubcategoriesModel({this.id, required this.code, required this.description, required this.idProductCategories, this.idEmpresa});

  /// Constructor que transforma un JSON de la API en un objeto Dart.
  factory ProductSubcategoriesModel.fromJson(Map<String, dynamic> json) {
    return ProductSubcategoriesModel(
      id: json['id'],
      code: json['codigo'] ?? '', // Valor por defecto si es null
      description: json['descripcion'] ?? '',
      idProductCategories: json['idGrupoProducto'] ?? 0, // Valor por defecto si es null
      idEmpresa: json['idEmpresa'],
    );
  }

  /// Convierte el objeto a JSON para enviarlo a la API.
  /// Incluye campos condicionales (solo si no son null).
  Map<String, dynamic> toJson() {
    return {
      'codigo': code,
      'descripcion': description,
      'idGrupoProducto': idProductCategories,
      if (id != null) 'id': id, // Solo incluye el campo 'id' si no es null
      if (idEmpresa != null) 'idEmpresa': idEmpresa, // Solo incluye el campo 'idEmpresa' si no es null
    };
  }
}
