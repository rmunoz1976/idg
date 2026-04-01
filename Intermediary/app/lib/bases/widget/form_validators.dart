/// Clase utilitaria que contiene validadores de formulario comunes
class FormValidators {
  // Expresiones regulares precompiladas para validaciones
  static final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  static final usernameRegex = RegExp(r'^[A-Za-z0-9]+$');
  static final nameRegex = RegExp(r"^[\p{L}\s'\-\.]+$", unicode: true);
  static final nameAdministrativeDivisionsRegex = RegExp(
    r"^[\p{L}\s'\-.,)(]+$",
    unicode: true,
  );
  static final nameCurrenciesCountriesRegex = RegExp(
    r"^[\p{L}\s'\-.,)(]+$",
    unicode: true,
  );
  static final numberRegex = RegExp(r'^[0-9]+$');
  static final phoneRegex = RegExp(r'^[0-9]{7,15}$');
  static final passwordUpperRegex = RegExp(r'[A-Z]');
  static final passwordLowerRegex = RegExp(r'[a-z]');
  static final passwordNumberRegex = RegExp(r'[0-9]');

  /// Valida que un campo requerido no esté vacío
  static String? validateOkRequired(
    String? value,
    String errorMessage, {
    int minLength = 1,
    int? maxLength,
  }) {
    if (value == null || value.isEmpty) {
      return errorMessage;
    }
    if (value.length < minLength) {
      return 'Minimum length is $minLength characters';
    }
    if (maxLength != null && value.length > maxLength) {
      return 'Maximum length is $maxLength characters';
    }
    return null;
  }

  /// Valida que un email tenga formato correcto y longitud adecuada
  static String? validateEmail(String? value, {bool isRequired = true}) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'This field is required';
    }
    if (value != null && value.isNotEmpty) {
      if (value.isEmpty || value.length > 64) {
        return 'Email must be between 1 and 64 characters long';
      }
      if (!emailRegex.hasMatch(value)) {
        return 'Enter a valid email';
      }
    }
    return null;
  }

  /// Valida un nombre de usuario con longitud y caracteres permitidos
  static String? validateUsername(String? value, {bool isRequired = true}) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'This field is required';
    }
    if (value != null && value.isNotEmpty) {
      if (value.length < 10 || value.length > 16) {
        return 'Username must be between 10 and 16 characters long';
      }
      if (!usernameRegex.hasMatch(value)) {
        return 'Only letters (A-Z, a-z) and numbers (0-9) are allowed';
      }
    }
    return null;
  }

  /// Valida una contraseña cumple con los requisitos de seguridad
  static String? validatePassword(String? value, {bool isRequired = true}) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'This field is required';
    }
    if (value != null && value.isNotEmpty) {
      if (value.length < 10 || value.length > 16) {
        return 'Password must be between 10 and 16 characters long';
      }
      if (!passwordUpperRegex.hasMatch(value) ||
          !passwordLowerRegex.hasMatch(value) ||
          !passwordNumberRegex.hasMatch(value)) {
        return 'Must contain at least one uppercase letter, one lowercase letter and one number';
      }
    }
    return null;
  }

  /// Valida nombres de personas con caracteres especiales permitidos
  static String? validateName(
    String? value, {
    bool isRequired = true,
    int minLength = 1,
    int maxLength = 32,
    String fieldName = 'Name',
  }) {
    if (isRequired && (value == null || value.isEmpty)) {
      return '$fieldName is required';
    }
    if (value != null && value.isNotEmpty) {
      if (value.length < minLength || value.length > maxLength) {
        return '$fieldName must be between $minLength and $maxLength characters long';
      }
      if (!nameRegex.hasMatch(value)) {
        return 'Only letters, spaces, and common symbols (\' - .) are allowed';
      }
    }
    return null;
  }

  /// Valida nombres de divisiones administrativas con caracteres especiales permitidos
  static String? validateAdministrativeDivisionsName(
    String? value, {
    bool isRequired = true,
    int minLength = 1,
    int maxLength = 128,
  }) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'This field is required';
    }
    if (value != null && value.isNotEmpty) {
      if (value.length < minLength || value.length > maxLength) {
        return 'Must be between $minLength and $maxLength characters long';
      }
      if (!nameAdministrativeDivisionsRegex.hasMatch(value)) {
        return 'Only letters, spaces, and common symbols (\' - . ,) are allowed';
      }
    }
    return null;
  }

  /// Valida nombres de divisiones administrativas con caracteres especiales permitidos
  static String? validateCurrenciesCountriesName(
    String? value, {
    bool isRequired = true,
    int minLength = 1,
    int maxLength = 128,
  }) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'This field is required';
    }
    if (value != null && value.isNotEmpty) {
      if (value.length < minLength || value.length > maxLength) {
        return 'Must be between $minLength and $maxLength characters long';
      }

      if (!nameCurrenciesCountriesRegex.hasMatch(value)) {
        return 'Only letters, spaces, and common symbols (\' - . ,) are allowed';
      }
    }
    return null;
  }

  /// Valida que el valor sea un número válido
  static String? validateNumber(
    String? value, {
    bool isRequired = true,
    int? min,
    int? max,
  }) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'This field is required';
    }
    if (value != null && value.isNotEmpty) {
      if (!numberRegex.hasMatch(value)) {
        return 'Enter a valid number';
      }
      final number = int.tryParse(value);
      if (number == null) {
        return 'Must be a valid number';
      }
      if (min != null && number < min) {
        return 'Must be at least $min';
      }
      if (max != null && number > max) {
        return 'Must be at most $max';
      }
    }
    return null;
  }

  /// Valida que un número de teléfono tenga formato correcto
  static String? validatePhone(String? value, {bool isRequired = true}) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'This field is required';
    }
    if (value != null && value.isNotEmpty && !phoneRegex.hasMatch(value)) {
      return 'Enter a valid phone number (7-15 digits)';
    }
    return null;
  }

  /// Valida que un número esté dentro de un rango específico
  static String? validateNumberRange(
    String? value,
    int min,
    int max,
    String errorMessage,
  ) {
    if (value == null || value.isEmpty) {
      return errorMessage;
    }

    final number = int.tryParse(value);
    if (number == null) {
      return 'Must be a valid number';
    }

    if (number < min || number > max) {
      return 'Must be between $min and $max';
    }

    return null;
  }

  // Validaciones específicas para los campos requeridos

  /// Valida el campo firstName (1-32 caracteres)
  static String? validateFirstName(String? value, {bool isRequired = true}) {
    return validateName(
      value,
      isRequired: isRequired,
      minLength: 1,
      maxLength: 32,
      fieldName: 'First name',
    );
  }

  /// Valida el campo secondName (0-32 caracteres)
  static String? validateSecondName(String? value, {bool isRequired = false}) {
    return validateName(
      value,
      isRequired: isRequired,
      minLength: 0,
      maxLength: 32,
      fieldName: 'Second name',
    );
  }

  /// Valida el campo firstLastName (1-32 caracteres)
  static String? validateFirstLastName(
    String? value, {
    bool isRequired = true,
  }) {
    return validateName(
      value,
      isRequired: isRequired,
      minLength: 1,
      maxLength: 32,
      fieldName: 'First last name',
    );
  }

  /// Valida el campo secondLastName (0-32 caracteres)
  static String? validateSecondLastName(
    String? value, {
    bool isRequired = false,
  }) {
    return validateName(
      value,
      isRequired: isRequired,
      minLength: 0,
      maxLength: 32,
      fieldName: 'Second last name',
    );
  }

  /// Valida el campo _idNumber (100-999)
  static String? validateIdNumber(String? value, {bool isRequired = true}) {
    return validateNumber(value, isRequired: isRequired, min: 100, max: 999);
  }
}

/*


/// Clase utilitaria que contiene validadores de formulario comunes
class FormValidators {
  // Expresiones regulares precompiladas para validaciones
  static final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  static final usernameRegex = RegExp(r'^[A-Za-z0-9]+$');
  static final nameRegex = RegExp(r"^[\p{L}\s'\-\.]+$", unicode: true);
  static final nameAdministrativeDivisionsRegex = RegExp(r"^[\p{L}\s'\-.,]+$", unicode: true);
  static final numberRegex = RegExp(r'^[0-9]+$');
  static final phoneRegex = RegExp(r'^[0-9]{7,15}$');
  static final passwordUpperRegex = RegExp(r'[A-Z]');
  static final passwordLowerRegex = RegExp(r'[a-z]');
  static final passwordNumberRegex = RegExp(r'[0-9]');

  /// Valida que un campo requerido no esté vacío
  static String? validateRequired(String? value, String errorMessage) {
    if (value == null || value.isEmpty) {
      return errorMessage;
    }
    return null;
  }

  /// Valida que un email tenga formato correcto
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email';
    }
    return null;
  }

  /// Valida un nombre de usuario con longitud y caracteres permitidos
  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }
    if (value.length < 8 || value.length > 16) {
      return 'Username must be 8-16 characters long';
    }
    if (!usernameRegex.hasMatch(value)) {
      return 'Only letters (A-Z, a-z) and numbers (0-9) are allowed';
    }
    return null;
  }

  /// Valida una contraseña cumple con los requisitos de seguridad
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }
    if (value.length < 8 || value.length > 16) {
      return 'Password must be 8-16 characters long';
    }
    if (!passwordUpperRegex.hasMatch(value) || !passwordLowerRegex.hasMatch(value) || !passwordNumberRegex.hasMatch(value)) {
      return 'Must contain at least one uppercase letter, one lowercase letter and one number';
    }
    return null;
  }

  /// Valida nombres de divisiones administrativas con caracteres especiales permitidos
  static String? validateAdministrativeDivisionsName(String? value, {bool isRequired = true}) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'This field is required';
    }
    if (value != null && value.isNotEmpty && !nameAdministrativeDivisionsRegex.hasMatch(value)) {
      return 'Only letters, spaces, and common symbols (\' - .) are allowed';
    }
    return null;
  }

  /// Valida nombres de personas con caracteres especiales permitidos
  static String? validateName(String? value, {bool isRequired = true}) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'This field is required';
    }
    if (value != null && value.isNotEmpty && !nameRegex.hasMatch(value)) {
      return 'Only letters, spaces, and common symbols (\' - .) are allowed';
    }
    return null;
  }

  /// Valida que el valor sea un número válido
  static String? validateNumber(String? value, {bool isRequired = true}) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'This field is required';
    }
    if (value != null && value.isNotEmpty && !numberRegex.hasMatch(value)) {
      return 'Enter a valid number';
    }
    return null;
  }

  /// Valida que un número de teléfono tenga formato correcto
  static String? validatePhone(String? value, {bool isRequired = true}) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'This field is required';
    }
    if (value != null && value.isNotEmpty && !phoneRegex.hasMatch(value)) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  /// Valida que un número esté dentro de un rango específico
  static String? validateNumberRange(String? value, int min, int max, String errorMessage) {
    if (value == null || value.isEmpty) {
      return errorMessage;
    }

    final number = int.tryParse(value);
    if (number == null) {
      return 'Must be a valid number';
    }

    if (number < min || number > max) {
      return 'Must be between $min and $max';
    }

    return null;
  }
}


*/
