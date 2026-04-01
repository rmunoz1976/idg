/// Modelo que representa una categoría de producto en el sistema.
/// Contiene código, descripción y asociación con empresa.
class ProductCategoriesModel {
  final int? id;
  final String code;
  final String description;
  final int? idEmpresa;

  /// Constructor principal de la clase.
  /// Requiere código y descripción; el ID y la empresa son opcionales.
  ProductCategoriesModel({this.id, required this.code, required this.description, this.idEmpresa});

  /// Crea una instancia del modelo a partir de un mapa JSON.
  /// Asigna valores por defecto para evitar valores nulos en campos obligatorios.
  factory ProductCategoriesModel.fromJson(Map<String, dynamic> json) {
    return ProductCategoriesModel(id: json['id'], code: json['codigo'] ?? '', description: json['descripcion'] ?? '', idEmpresa: json['idEmpresa']);
  }

  /// Convierte la instancia del modelo a un mapa JSON para enviar a la API.
  /// Incluye solo los campos que no son nulos para evitar enviar datos innecesarios.
  Map<String, dynamic> toJson() {
    return {'codigo': code, 'descripcion': description, if (id != null) 'id': id, if (idEmpresa != null) 'idEmpresa': idEmpresa};
  }
}
