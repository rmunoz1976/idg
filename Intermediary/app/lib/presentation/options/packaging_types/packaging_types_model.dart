/// Modelo que representa un tipo de empaque en el sistema.
/// Incluye código, descripción, referencia al tipo de material y empresa asociada.
class PackagingTypesModel {
  final int? id;
  final String code;
  final String description;
  final int idMaterialType;
  final int? idEmpresa;

  /// Constructor principal de la clase.
  /// Requiere código, descripción y el ID del tipo de material; ID y empresa son opcionales.
  PackagingTypesModel({this.id, required this.code, required this.description, required this.idMaterialType, this.idEmpresa});

  /// Crea una instancia del modelo a partir de un mapa JSON.
  /// Asigna valores por defecto para evitar valores nulos en campos obligatorios.
  factory PackagingTypesModel.fromJson(Map<String, dynamic> json) {
    return PackagingTypesModel(
      id: json['id'],
      code: json['codigo'] ?? '',
      description: json['descripcion'] ?? '',
      idMaterialType: json['idTipoMaterial'] ?? 0,
      idEmpresa: json['idEmpresa'],
    );
  }

  /// Convierte la instancia del modelo a un mapa JSON para enviar a la API.
  /// Incluye solo los campos que no son nulos para evitar enviar datos innecesarios.
  Map<String, dynamic> toJson() {
    return {
      'codigo': code,
      'descripcion': description,
      'idTipoMaterial': idMaterialType,
      if (id != null) 'id': id,
      if (idEmpresa != null) 'idEmpresa': idEmpresa,
    };
  }
}
