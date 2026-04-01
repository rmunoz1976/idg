/// Modelo que representa una subcategoría de productos,
/// que contiene un código, descripción, y referencia a una categoría de producto.
class LocationTypeModel {
  final int? id;
  final String code;
  final String description;

  /// Constructor principal para la subcategoría de productos
  LocationTypeModel({this.id, required this.code, required this.description});

  /// Constructor que transforma un JSON de la API en un objeto Dart.
  factory LocationTypeModel.fromJson(Map<String, dynamic> json) {
    return LocationTypeModel(
      id: json['id'],
      code: json['codigo'] ?? '', // Valor por defecto si es null
      description: json['descripcion'] ?? '',
    );
  }

  /// Convierte el objeto a JSON para enviarlo a la API.
  /// Incluye campos condicionales (solo si no son null).
  Map<String, dynamic> toJson() {
    return {
      'codigo': code,
      'descripcion': description,
      if (id != null) 'id': id, // Solo incluye el campo 'id' si no es null
    };
  }
}
