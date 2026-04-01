class Role {
  final int id;
  final String code;
  final String alias;

  Role({required this.id, required this.code, required this.alias});

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(id: json['id'], code: json['codigo'], alias: json['alias']);
  }
}

class PersonType {
  final int id;
  final String code;
  final String description;

  PersonType({required this.id, required this.code, required this.description});

  factory PersonType.fromJson(Map<String, dynamic> json) {
    return PersonType(id: json['id'], code: json['codigo'], description: json['descripcion']);
  }
}

class IdentificationType {
  final int id;
  final String code;
  final String description;
  final int idPersonType;

  IdentificationType({required this.id, required this.code, required this.description, required this.idPersonType});

  factory IdentificationType.fromJson(Map<String, dynamic> json) {
    return IdentificationType(id: json['id'], code: json['codigo'], description: json['descripcion'], idPersonType: json['idTipoPersona']);
  }
}

class UserProfile {
  final int userId;
  final String username;
  final String email;
  final int languageId;

  final int rolId;
  final String rolCode;

  final int contactIdentificationTypeId;
  final String contactIdentificationTypeCode;
  final String contactIdentificationTypeDescription;
  final int contactPersonTypeId;
  final String contactPersonTypeCode;
  final String contactIdentificationNumber;
  final String contactFirstName;
  final String contactSecondName;
  final String contactFirstLastName;
  final String contactSecondLastName;

  final int companyId;

  final int companyIdentificationTypeId;
  final String companyIdentificationTypeCode;
  final String companyIdentificationTypeDescription;
  final int companyPersonTypeId;
  final String companyPersonTypeCode;
  final String companyIdentificationNumber;
  final String companyVerificationDigit;
  final String companyAcronym;
  final String companyFullName;

  final int contactThirdAdministrativeDivisionId;
  final String contactAddress;
  final String contactPhone;
  final String contactMobile;
  final int contactPositionId;
  final String contactPositionDescription;

  UserProfile({
    required this.userId,
    required this.username,
    required this.email,
    required this.languageId,

    required this.rolId,
    required this.rolCode,

    required this.contactIdentificationTypeId,
    required this.contactIdentificationTypeCode,
    required this.contactIdentificationTypeDescription,
    required this.contactPersonTypeId,
    required this.contactPersonTypeCode,
    required this.contactIdentificationNumber,
    required this.contactFirstName,
    required this.contactSecondName,
    required this.contactFirstLastName,
    required this.contactSecondLastName,

    required this.companyId,

    required this.companyIdentificationTypeId,
    required this.companyIdentificationTypeCode,
    required this.companyIdentificationTypeDescription,
    required this.companyPersonTypeId,
    required this.companyPersonTypeCode,
    required this.companyIdentificationNumber,
    required this.companyVerificationDigit,
    required this.companyAcronym,
    required this.companyFullName,

    required this.contactThirdAdministrativeDivisionId,
    required this.contactAddress,
    required this.contactPhone,
    required this.contactMobile,
    required this.contactPositionId,
    required this.contactPositionDescription,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      userId: json['userId'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      languageId: json['languageId'] ?? 0,

      rolId: json['rolId'] ?? 0,
      rolCode: json['rolCode'] ?? '',

      contactIdentificationTypeId: json['contactIdentificationTypeId'] ?? 0,
      contactIdentificationTypeCode: json['contactIdentificationTypeCode'] ?? '',
      contactIdentificationTypeDescription: json['contactIdentificationTypeDescription'] ?? '',
      contactPersonTypeId: json['contactPersonTypeId'] ?? 0,
      contactPersonTypeCode: json['contactPersonTypeCode'] ?? '',
      contactIdentificationNumber: json['contactIdentificationNumber'] ?? '',
      contactFirstName: json['contactFirstName'] ?? '',
      contactSecondName: json['contactSecondName'] ?? '',
      contactFirstLastName: json['contactFirstLastName'] ?? '',
      contactSecondLastName: json['contactSecondLastName'] ?? '',

      companyId: json['companyId'] ?? 0,

      companyIdentificationTypeId: json['companyIdentificationTypeId'] ?? 0,
      companyIdentificationTypeCode: json['companyIdentificationTypeCode'] ?? '',
      companyIdentificationTypeDescription: json['companyIdentificationTypeDescription'] ?? '',
      companyPersonTypeId: json['companyPersonTypeId'] ?? 0,
      companyPersonTypeCode: json['companyPersonTypeCode'] ?? '',
      companyIdentificationNumber: json['companyIdentificationNumber'] ?? '',
      companyVerificationDigit: json['companyVerificationDigit'] ?? '',
      companyAcronym: json['companyAcronym'] ?? '',
      companyFullName: json['companyFullName'] ?? '',

      contactThirdAdministrativeDivisionId: json['contactThirdAdministrativeDivisionId'] ?? 0,
      contactAddress: json['contactAddress'] ?? '',
      contactPhone: json['contactPhone'] ?? '',
      contactMobile: json['contactMobile'] ?? '',
      contactPositionId: json['contactPositionId'] ?? 0,
      contactPositionDescription: json['contactPositionDescription'] ?? '',
    );
  }
}
