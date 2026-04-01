/// Modelo que representa las cantidades base en el sistema.
/// Contiene información básica como código y descripciones en español e inglés.
class BaseQuantitiesModel {
  final int? id;
  final String code;
  final String descriptionEs;
  final String descriptionEn;

  /// Constructor principal de la clase.
  /// Requiere código y descripciones, el ID es opcional.
  BaseQuantitiesModel({this.id, required this.code, required this.descriptionEs, required this.descriptionEn});

  /// Crea una instancia del modelo a partir de un mapa JSON.
  /// En caso de que alguna propiedad no exista o sea nula en el JSON,
  /// se asigna un string vacío para evitar errores.
  factory BaseQuantitiesModel.fromJson(Map<String, dynamic> json) {
    return BaseQuantitiesModel(
      id: json['id'],
      code: json['codigo'] ?? '',
      descriptionEs: json['descripcionEs'] ?? '',
      descriptionEn: json['descripcionEn'] ?? '',
    );
  }

  /// Convierte la instancia del modelo a un mapa JSON compatible con la API.
  /// Incluye el ID solo si no es nulo para evitar enviar datos innecesarios.
  Map<String, dynamic> toJson() {
    return {'codigo': code, 'descripcionEs': descriptionEs, 'descripcionEn': descriptionEn, if (id != null) 'id': id};
  }
}
