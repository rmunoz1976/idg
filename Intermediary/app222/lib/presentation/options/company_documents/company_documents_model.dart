/// Modelo que representa documentos asociados a una empresa.
/// Incluye información del documento, tipo, ubicación y datos básicos de la empresa.
class CompanyDocumentsModel {
  final int? id;
  final String identification;
  final String fullName;
  final String acronym;
  final int fileTypeId;
  final String? base64;
  final String hash;
  final String fileName;
  final String extension;
  final int location;
  final int? idEmpresa;

  /// Constructor principal que requiere todos los campos excepto los opcionales.
  CompanyDocumentsModel({
    this.id,
    required this.identification,
    required this.fullName,
    required this.acronym,
    required this.fileTypeId,
    required this.base64,
    required this.hash,
    required this.fileName,
    required this.extension,
    required this.location,
    this.idEmpresa,
  });

  /// Crea una instancia del modelo a partir de un mapa JSON.
  /// Asigna valores por defecto para evitar nulos en campos obligatorios.
  factory CompanyDocumentsModel.fromJson(Map<String, dynamic> json) {
    return CompanyDocumentsModel(
      id: json['id'],
      identification: json['identificacion'],
      fullName: json['nombreCompleto'],
      acronym: json['sigla'],
      fileTypeId: json['idTipoArchivo'],
      base64: json['base64'],
      hash: json['hash'] ?? '',
      fileName: json['nombre'] ?? '',
      extension: json['extension'] ?? '',
      location: json['idUbicacion'] ?? 0,
      idEmpresa: json['idEmpresa'],
    );
  }

  /// Convierte la instancia del modelo a un mapa JSON para enviar a la API.
  /// Incluye solo los campos que no son nulos para evitar enviar datos innecesarios.
  Map<String, dynamic> toJson() {
    return {
      'identificacion': identification,
      'nombreCompleto': fullName,
      'sigla': acronym,
      'idTipoArchivo': fileTypeId,
      'base64': base64,
      'hash': hash,
      'nombre': fileName,
      'extension': extension,
      'idUbicacion': location,
      if (id != null) 'id': id,
      if (idEmpresa != null) 'id_empresa': idEmpresa,
    };
  }
}
