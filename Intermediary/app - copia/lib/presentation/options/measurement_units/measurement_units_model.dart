/// Modelo que representa una unidad de medida en el sistema.
/// Incluye código, descripción, símbolo, si es unidad principal y la magnitud base asociada.
class MeasurementUnitModel {
  final int? id;
  final String code;
  final String description;
  final int mainUnit;
  final String symbol;
  final int idBaseQuantities;
  final int? idEmpresa;

  /// Constructor principal de la clase.
  /// Requiere todos los campos excepto ID y empresa, que son opcionales.
  MeasurementUnitModel({
    this.id,
    required this.code,
    required this.description,
    required this.mainUnit,
    required this.symbol,
    required this.idBaseQuantities,
    this.idEmpresa,
  });

  /// Crea una instancia del modelo a partir de un mapa JSON.
  /// Asigna valores por defecto para evitar valores nulos en campos obligatorios.
  factory MeasurementUnitModel.fromJson(Map<String, dynamic> json) {
    return MeasurementUnitModel(
      id: json['id'],
      code: json['codigo'] ?? '',
      description: json['descripcion'] ?? '',
      mainUnit: json['unidadPrincipal'] ?? 0,
      symbol: json['simbolo'] ?? '',
      idBaseQuantities: json['idMagnitudMedida'] ?? 0,
      idEmpresa: json['idEmpresa'],
    );
  }

  /// Convierte la instancia del modelo a un mapa JSON para enviar a la API.
  /// Incluye solo los campos que no son nulos para evitar enviar datos innecesarios.
  Map<String, dynamic> toJson() {
    return {
      'codigo': code,
      'descripcion': description,
      'unidadPrincipal': mainUnit,
      'simbolo': symbol,
      'idMagnitudMedida': idBaseQuantities,
      if (id != null) 'id': id,
      if (idEmpresa != null) 'idEmpresa': idEmpresa,
    };
  }
}
