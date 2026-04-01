/// Modelo que representa una empresa en el sistema
class CompanyModel {
  final int? id;
  final int identificationTypeId;
  final String identificationNumber;
  final String? verificationDigit;
  final String? acronym;
  final String fullName;

  /// Constructor principal para la empresa
  CompanyModel({
    this.id,
    required this.identificationTypeId,
    required this.identificationNumber,
    this.verificationDigit,
    this.acronym,
    required this.fullName,
  });

  /// Constructor que transforma un JSON de la API en un objeto Dart
  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      id: json['id'],
      identificationTypeId: json['idTipoIdentificacion'] ?? 0,
      identificationNumber: json['identificacion'] ?? '',
      verificationDigit: json['dv'],
      acronym: json['sigla'],
      fullName: json['nombreCompleto'] ?? '',
    );
  }

  /// Convierte el objeto a JSON para enviarlo a la API
  /// Incluye campos condicionales (solo si no son null)
  Map<String, dynamic> toJson() {
    return {
      'idTipoIdentificacion': identificationTypeId,
      'identificacion': identificationNumber,
      if (verificationDigit != null) 'dv': verificationDigit,
      if (acronym != null) 'sigla': acronym,
      'nombreCompleto': fullName,
      if (id != null) 'id': id,
    };
  }
}

/// Modelo para los tipos de identificación
class IdentificationType {
  final int id;
  final String description;
  final String code;

  IdentificationType({required this.id, required this.description, required this.code});

  factory IdentificationType.fromJson(Map<String, dynamic> json) {
    return IdentificationType(id: json['id'], description: json['descripcion'], code: json['codigo']);
  }
}
