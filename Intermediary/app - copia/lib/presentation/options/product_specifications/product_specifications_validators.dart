import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/bases/widget/form_validators.dart';

/// Clase que contiene las validaciones para los campos de Product Specifications
class ProductSpecificationsValidators {
  final _textStrings = ProductSpecificationsStrings();

  /// Valida que la descripción no esté vacía
  String? validateDescription(String value) {
    return FormValidators.validateOkRequired(
      value,
      _textStrings.descriptionRequired,
      minLength: 1,
      maxLength: 16,
    );
  }

  /// Valida que el id del producto sea válido (no nulo ni cero)
  String? validateIdProduct(int? value) {
    return (value == null || value == 0) ? _textStrings.productRequired : null;
  }

  /// Valida que el id del tipo de empaque sea válido
  String? validateIdTipoEmpaque(int? value) {
    return (value == null || value == 0)
        ? _textStrings.packagingTypeRequired
        : null;
  }

  /// Valida que el id de la unidad de medida para dimensiones sea válido
  String? validateIdUmDimension(int? value) {
    return (value == null || value == 0)
        ? _textStrings.dimensionUnitRequired
        : null;
  }

  /// Valida que la altura no esté vacía
  String? validateHeight(String value) {
    return FormValidators.validateOkRequired(
      value,
      _textStrings.heightRequired,
      minLength: 1,
      maxLength: 12,
    );
  }

  /// Valida que la longitud no esté vacía
  String? validateLength(String value) {
    return FormValidators.validateOkRequired(
      value,
      _textStrings.lengthRequired,
      minLength: 1,
      maxLength: 12,
    );
  }

  /// Valida que el ancho no esté vacío
  String? validateWidth(String value) {
    return FormValidators.validateOkRequired(
      value,
      _textStrings.widthRequired,
      minLength: 1,
      maxLength: 12,
    );
  }

  /// Valida que el id de la unidad de medida para masa sea válido
  String? validateIdUmMass(int? value) {
    return (value == null || value == 0) ? _textStrings.massUnitRequired : null;
  }

  /// Valida que la masa no esté vacía
  String? validateMass(String value) {
    return FormValidators.validateOkRequired(
      value,
      _textStrings.massRequired,
      minLength: 1,
      maxLength: 12,
    );
  }

  /// Valida que el id de marca sea válido
  String? validateIdMarca(int? value) {
    return (value == null || value == 0) ? _textStrings.brandRequired : null;
  }

  /// Valida que el id de color sea válido
  String? validateIdColor(int? value) {
    return (value == null || value == 0) ? _textStrings.colorRequired : null;
  }

  /// Valida que el id de moneda sea válido
  String? validateIdMoneda(int? value) {
    return (value == null || value == 0) ? _textStrings.currencyRequired : null;
  }

  /// Valida que el precio no esté vacío
  String? validatePrice(String value) {
    return FormValidators.validateOkRequired(
      value,
      _textStrings.priceRequired,
      minLength: 1,
      maxLength: 12,
    );
  }
}
