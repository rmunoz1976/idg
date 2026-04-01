/// Modelo que representa un color en el sistema.
/// Incluye código, descripción y valores RGB junto con la empresa asociada.
class ColorsModel {
  final int? id;
  final String code;
  final String description;
  final int red;
  final int green;
  final int blue;
  final int? idEmpresa;

  /// Constructor principal de la clase.
  /// Requiere código, descripción y valores RGB; el ID y la empresa son opcionales.
  ColorsModel({this.id, required this.code, required this.description, required this.red, required this.green, required this.blue, this.idEmpresa});

  /// Crea una instancia del modelo a partir de un mapa JSON.
  /// Asigna valores por defecto en caso de que ciertos campos no estén presentes o sean nulos.
  factory ColorsModel.fromJson(Map<String, dynamic> json) {
    return ColorsModel(
      id: json['id'],
      code: json['codigo'] ?? '',
      description: json['descripcion'] ?? '',
      red: json['rojo'] ?? 0,
      green: json['verde'] ?? 0,
      blue: json['azul'] ?? 0,
      idEmpresa: json['idEmpresa'],
    );
  }

  /// Convierte la instancia del modelo a un mapa JSON para enviar a la API.
  /// Incluye solo los campos que no son nulos para evitar enviar datos innecesarios.
  Map<String, dynamic> toJson() {
    return {
      'codigo': code,
      'descripcion': description,
      'rojo': red,
      'verde': green,
      'azul': blue,
      if (id != null) 'id': id,
      if (idEmpresa != null) 'idEmpresa': idEmpresa,
    };
  }
}
