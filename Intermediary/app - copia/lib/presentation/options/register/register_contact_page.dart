// 1. Importaciones
import 'dart:async';
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/bases/layout/footer_page.dart';
import 'package:app/core/services/storage_service.dart';
import 'package:app/presentation/options/register/register_model.dart';
import 'package:app/presentation/options/register/register_user_service.dart';
import 'package:app/presentation/searchs_administrative_divisions/searchs_administrative_divisions_model.dart';
import 'package:app/presentation/searchs_administrative_divisions/searchs_administrative_divisions_service.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:app/bases/widget/base_form_page.dart';
import 'package:app/bases/widget/custom_dropdown.dart';
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:app/bases/widget/form_action_buttons.dart';
import 'package:app/bases/widget/form_container.dart';
import 'package:app/bases/widget/form_validators.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/constans/app_routes.dart';
import 'register_contact_service.dart';

// 2. CONSTANTES
final _textStrings = const RegisterContactStrings();

// 5. Widget Principal
/// Página de registro de contacto de usuario que maneja la información de contacto
/// y datos empresariales del usuario durante el proceso de registro.
class UserRegisterContactPage extends StatefulWidget {
  const UserRegisterContactPage({super.key});

  @override
  State<UserRegisterContactPage> createState() =>
      _UserRegisterContactPageState();
}

// 6. Estado del Widget
class _UserRegisterContactPageState extends State<UserRegisterContactPage> {
  // 8. Variables
  late String _email;
  late String _username;
  //late String _password;
  late int _roleId;
  late int _identificationTypeId;
  late int _selectedIdTipoPersona;
  late String _idNumber;
  late String _firstName;
  late String _secondName;
  late String _firstLastName;
  late String _secondLastName;

  int? _selectedTypeId;
  String? _selectedType;
  int? _selectedIdentificationTypeId;
  String? _selectedIdentificationType;
  int _selectedAdministrativeDivisionsId = 0;

  List<String> _types = [];
  List<PersonType> _typesList = [];
  List<String> _identificationType = [];
  List<IdentificationType> _identificationTypeList = [];
  List<SearchAdministrativeDivisions> _administrativeDivisions = [];

  bool _isLoadingTypes = true;
  bool _isLoadingIdentificationTypes = true;
  bool _isSearchingAdministrativeDivisions = false;

  String? _typeError;
  String? _identificationNumberError;
  String? _verificationDigitError;
  String? _fullNameError;
  String? _administrativeDivisionsNameError;
  String? _mobileError;
  String? _idTypeError;

  // 7. Controladores
  final TextEditingController _identificationNumberController =
      TextEditingController();
  final TextEditingController _verificationDigitController =
      TextEditingController();
  final TextEditingController _acronymController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _administrativeDivisionsSearchController =
      TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _positionController = TextEditingController();

  Timer? _debounce;
  bool _hasAdministrativeDivisionsLoaded = false;

  late final int getUserId;

  // 9. Métodos de ciclo de vida
  @override
  void initState() {
    super.initState();
    _loadDataFromPreviousPage();

    getUserId = StorageService().getUserId();

    if (getUserId == 0) {
      _initializeDefaultValues();
      _loadInitialData(true);
    } else {
      _loadUserContactProfile(getUserId);
      _loadInitialData(false);
    }
  }

  @override
  void dispose() {
    _identificationNumberController.dispose();
    _verificationDigitController.dispose();
    _acronymController.dispose();
    _fullNameController.dispose();
    _administrativeDivisionsSearchController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _mobileController.dispose();
    _positionController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // 14. Métodos de construcción de UI
  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      child: BaseFormPage(
        title: _textStrings.pageName,
        form: FormContainer(
          children: [
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildTypeDropdown(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildIdentificationTypeDropdown(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildIdentificationNumberField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildVerificationDigitField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildAcronymField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildFullNameField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildSearchAdministrativeDivisions(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildAddressField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildPhoneField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildMobileField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildPositionField(),
            const SizedBox(height: AppConst.spaceSizedBox10),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  /// Construye el dropdown para seleccionar el tipo de persona/empresa
  Widget _buildTypeDropdown() {
    if (_isLoadingTypes) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_types.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppConst.primaryLightGreen),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.business,
                  size: 24,
                  color: AppConst.primaryLightGreen,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _textStrings.noTypesAvailable,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.type,
      items: _types,
      value: _selectedType,
      errorText: _typeError,
      onChanged: (value) async {
        if (value == null || value == _selectedType) return;

        setState(() {
          _selectedType = value;
          final selectedType = _typesList.firstWhere(
            (type) => type.description == value,
          );
          _selectedTypeId = selectedType.id;
          _selectedIdentificationType = null;
          _selectedIdentificationTypeId = null;
        });

        _validateType(value);
        await _loadIdentificationTypes(true, _selectedTypeId!);
      },
      prefixIcon: Icons.business,
      iconSize: 24,
    );
  }

  /// Construye el dropdown para seleccionar el tipo de identificación
  Widget _buildIdentificationTypeDropdown() {
    if (_isLoadingIdentificationTypes) {
      return Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 8),
          Text(_textStrings.loadingIdentificationTypes),
        ],
      );
    }

    if (_identificationType.isEmpty) {
      return Column(
        children: [
          const Icon(Icons.warning, color: Colors.orange),
          const SizedBox(height: 8),
          Text(_textStrings.noIdentificationTypesAvailable),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.idIdentificationType,
      items: _identificationType,
      value: _selectedIdentificationType,
      errorText: _idTypeError,
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          _selectedIdentificationType = value;
          _selectedIdentificationTypeId =
              _identificationTypeList
                  .firstWhere((type) => type.description == value)
                  .id;
        });
        _validateIdType(value);
      },
      prefixIcon: Icons.credit_card,
    );
  }

  /// Construye el campo para ingresar el número de identificación
  Widget _buildIdentificationNumberField() {
    return CustomTextField(
      controller: _identificationNumberController,
      label: _textStrings.identificationNumber,
      icon: Icons.numbers,
      errorText: _identificationNumberError,
      onChanged: _validateIdentificationNumber,
      keyboardType: TextInputType.number,
    );
  }

  /// Construye el campo para ingresar el dígito de verificación
  Widget _buildVerificationDigitField() {
    return CustomTextField(
      controller: _verificationDigitController,
      label: _textStrings.verificationDigit,
      icon: Icons.confirmation_number,
      errorText: _verificationDigitError,
      onChanged: _validateVerificationDigit,
      keyboardType: TextInputType.number,
      maxLength: 1,
    );
  }

  /// Construye el campo para ingresar el acrónimo
  Widget _buildAcronymField() {
    return CustomTextField(
      controller: _acronymController,
      label: _textStrings.acronym,
      icon: Icons.short_text,
      onChanged: (_) {},
    );
  }

  /// Construye el campo para ingresar el nombre completo
  Widget _buildFullNameField() {
    return CustomTextField(
      controller: _fullNameController,
      label: _textStrings.fullName,
      icon: Icons.add_business,
      errorText: _fullNameError,
      onChanged: _validateFullName,
    );
  }

  /// Construye el campo de búsqueda de divisiones administrativas
  Widget _buildSearchAdministrativeDivisions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          controller: _administrativeDivisionsSearchController,
          label: _textStrings.nameAdministrativeDivisions,
          hintText: _textStrings.hintAdministrativeDivisions,
          prefixIcon: Icons.location_city,
          suffixIcon: Icons.search,
          onChanged: (query) {
            if (query.isNotEmpty) {
              _hasAdministrativeDivisionsLoaded = false;
            }

            if (query.length >= 3) {
              _onSearchAdministrativeDivisionsChanged(query);
            } else {
              setState(() {
                _administrativeDivisions = [];
              });
            }
          },
          onTap: () {},
          errorText: _administrativeDivisionsNameError,
        ),
        const SizedBox(height: AppConst.spaceSizedBox10),
        if (_isSearchingAdministrativeDivisions)
          const Center(child: CircularProgressIndicator())
        else if (_administrativeDivisions.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _administrativeDivisions.length,
              itemBuilder: (context, index) {
                final divisions = _administrativeDivisions[index];
                if (!_hasAdministrativeDivisionsLoaded) {
                  return Card(
                    color: Colors.grey[900],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: ListTile(
                      title: Text(
                        divisions.displayLocation,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _administrativeDivisionsSearchController.text =
                              divisions.displayLocation;
                          _selectedAdministrativeDivisionsId =
                              divisions.idAdministativeDivision;
                          _administrativeDivisions = [];
                          _administrativeDivisionsNameError = null;
                        });
                      },
                    ),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
            ),
          ),
      ],
    );
  }

  /// Construye el campo para ingresar la dirección
  Widget _buildAddressField() {
    return CustomTextField(
      controller: _addressController,
      label: _textStrings.address,
      icon: Icons.home,
      onChanged: (_) {},
    );
  }

  /// Construye el campo para ingresar el teléfono fijo
  Widget _buildPhoneField() {
    return CustomTextField(
      controller: _phoneController,
      label: _textStrings.phone,
      icon: Icons.phone,
      onChanged: _validatePhone,
      keyboardType: TextInputType.phone,
    );
  }

  /// Construye el campo para ingresar el teléfono móvil
  Widget _buildMobileField() {
    return CustomTextField(
      controller: _mobileController,
      label: _textStrings.mobile,
      icon: Icons.phone_android,
      errorText: _mobileError,
      onChanged: _validateMobile,
      keyboardType: TextInputType.phone,
    );
  }

  /// Construye el campo para ingresar el cargo/posición
  Widget _buildPositionField() {
    return CustomTextField(
      controller: _positionController,
      label: _textStrings.position,
      icon: Icons.work,
      onChanged: _validatePosition,
    );
  }

  /// Construye los botones de acción del formulario
  Widget _buildActionButtons() {
    return FormActionButtons(
      backText: _textStrings.back,
      primaryText: (getUserId == 0) ? _textStrings.submit : _textStrings.update,
      onBackPressed: () => Get.back(),
      onPrimaryPressed: _onSubmitPressed,
      isFormValid: _isFormValid,
    );
  }

  // 12. Métodos de validación
  /// Valida el tipo de persona/empresa seleccionado
  void _validateType(String? value) {
    setState(() {
      _typeError = FormValidators.validateOkRequired(
        value,
        _textStrings.requiredField,
      );
    });
  }

  /// Valida el tipo de identificación seleccionado
  void _validateIdType(String? value) {
    setState(() {
      _idTypeError = FormValidators.validateOkRequired(
        value,
        _textStrings.requiredField,
      );
    });
  }

  /// Valida el número de identificación ingresado
  void _validateIdentificationNumber(String value) {
    setState(() {
      _identificationNumberError = FormValidators.validateNumber(
        value,
        isRequired: true,
      );
    });
  }

  /// Valida el dígito de verificación ingresado
  void _validateVerificationDigit(String value) {
    setState(() {
      _verificationDigitError = FormValidators.validateNumber(
        value,
        isRequired: true,
      );
    });
  }

  /// Valida el nombre completo ingresado
  void _validateFullName(String value) {
    setState(() {
      _fullNameError = FormValidators.validateName(value, isRequired: true);
    });
  }

  /// Valida la división administrativa seleccionada
  void _validateAdministrativeDivisionsName(String value) {
    setState(() {
      _administrativeDivisionsNameError =
          FormValidators.validateAdministrativeDivisionsName(
            value,
            isRequired: true,
          );
    });
  }

  /// Valida el número de teléfono fijo ingresado
  void _validatePhone(String value) {
    FormValidators.validatePhone(value, isRequired: false);
  }

  /// Valida el número de teléfono móvil ingresado
  void _validateMobile(String value) {
    setState(() {
      _mobileError = FormValidators.validatePhone(value, isRequired: true);
    });
  }

  /// Valida el cargo/posición ingresado
  void _validatePosition(String value) {
    // No validation needed
  }

  /// Valida todos los campos del formulario
  void _validateAllFields() {
    _validateType(_selectedType);
    _validateIdType(_selectedIdentificationType);
    _validateIdentificationNumber(_identificationNumberController.text);
    _validateVerificationDigit(_verificationDigitController.text);
    _validateAdministrativeDivisionsName(
      _administrativeDivisionsSearchController.text,
    );
    _validateFullName(_fullNameController.text);
    _validateMobile(_mobileController.text);
  }

  /// Verifica si el formulario es válido
  bool get _isFormValid {
    return _idTypeError == null &&
        _identificationNumberError == null &&
        _verificationDigitError == null &&
        _fullNameError == null &&
        _administrativeDivisionsNameError == null &&
        _mobileError == null &&
        _selectedType != null &&
        _selectedIdentificationType != null &&
        _identificationNumberController.text.isNotEmpty &&
        _verificationDigitController.text.isNotEmpty &&
        _fullNameController.text.isNotEmpty &&
        _mobileController.text.isNotEmpty;
  }

  // 10. Métodos de carga de datos
  /// Carga los datos de la página anterior
  void _loadDataFromPreviousPage() {
    final args = Get.arguments as Map<String, dynamic>?;

    if (args != null) {
      setState(() {
        _email = args['_email'] ?? 'No email';
        _username = args['_username'] ?? 'No username';
        //        _password = args['_password'] ?? 'No password';
        _roleId = args['_roleId'] ?? 0;
        _identificationTypeId = args['_identificationTypeId'] ?? 0;
        _selectedIdTipoPersona = args['_selectedIdTipoPersona'] ?? 0;
        _idNumber = args['_idNumber'] ?? 'No id number';
        _firstName = args['_firstName'] ?? 'No first name';
        _secondName = args['_secondName'] ?? '';
        _firstLastName = args['_firstLastName'] ?? 'No first last name';
        _secondLastName = args['_secondLastName'] ?? '';
      });
    }
  }

  /// Carga los datos iniciales necesarios para el formulario
  Future<void> _loadInitialData(bool full) async {
    try {
      await _loadTypes(_selectedIdTipoPersona);

      if (_identificationTypeId != 0 && mounted) {
        try {
          final idTypeList = await fetchIdentificationTypesContact(
            full,
            _selectedIdTipoPersona,
          );

          if (idTypeList.isEmpty) {
            if (mounted) {
              setState(() {
                _isLoadingIdentificationTypes = false;
                _identificationType = [];
              });
            }
            return;
          }

          final selectedIdType = idTypeList.firstWhere(
            (idType) => idType.id == _identificationTypeId,
            orElse: () => idTypeList.first,
          );

          if (mounted) {
            setState(() {
              _identificationTypeList = idTypeList;
              _identificationType =
                  idTypeList.map((t) => t.description).toList();
              _selectedIdentificationType = selectedIdType.description;
              _selectedIdentificationTypeId = selectedIdType.id;
              _isLoadingIdentificationTypes = false;
            });
          }
        } catch (e) {
          Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
          if (mounted) {
            setState(() {
              _isLoadingIdentificationTypes = false;
              _identificationType = [];
            });
          }
        }
      } else if (_selectedTypeId != null && mounted) {
        await _loadIdentificationTypes(false, _selectedTypeId!);
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      if (mounted) {
        setState(() => _isLoadingIdentificationTypes = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_textStrings.erroLoadingInitial}: ${e.toString()}',
            ),
          ),
        );
      }
    }
  }

  /// Carga los tipos de persona/empresa disponibles
  Future<void> _loadTypes(int selectedIdTipoPersona) async {
    if (!mounted) return;
    setState(() => _isLoadingTypes = true);

    try {
      final tipos = await fetchTypes();
      if (!mounted) return;

      setState(() {
        _typesList = tipos;
        _types = tipos.map((t) => t.description).toList();

        if (_types.isNotEmpty) {
          PersonType? matchingType;
          try {
            matchingType = _typesList.firstWhere(
              (type) => type.id == selectedIdTipoPersona,
            );
          } catch (e) {
            Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
            matchingType = _typesList.first;
          }

          _selectedType = matchingType.description;
          _selectedTypeId = matchingType.id;
        }
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_textStrings.erroLoadingTypes}: ${e.toString()}'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingTypes = false);
      }
    }
  }

  /// Carga los tipos de identificación disponibles para un tipo de persona/empresa
  Future<void> _loadIdentificationTypes(bool all, int searchTerm) async {
    if (!mounted) return;

    setState(() => _isLoadingIdentificationTypes = true);

    try {
      final tipos = await fetchIdentificationTypesContact(all, searchTerm);
      if (!mounted) return;

      setState(() {
        _identificationTypeList = tipos;
        _identificationType = tipos.map((t) => t.description).toList();
        _isLoadingIdentificationTypes = false;

        if (_identificationType.isNotEmpty &&
            _selectedIdentificationType == null) {
          _selectedIdentificationType = _identificationType.first;
          _selectedIdentificationTypeId = tipos.first.id;
        }
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      if (mounted) {
        setState(() {
          _isLoadingIdentificationTypes = false;
          _identificationType = [];
        });
      }
    }
  }

  // 11. Manejo de eventos
  /// Maneja la búsqueda de divisiones administrativas cuando cambia el texto
  void _onSearchAdministrativeDivisionsChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    if (query.isEmpty) {
      setState(() => _administrativeDivisions = []);
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (!mounted) return;

      setState(() => _isSearchingAdministrativeDivisions = true);

      try {
        List<SearchAdministrativeDivisions> administrativeDivisions =
            await fetchSearchAdministrativeDivisions(query);

        if (!mounted) return;

        setState(() {
          _administrativeDivisions = administrativeDivisions;
          _isSearchingAdministrativeDivisions = false;
        });
      } catch (e) {
        Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
        if (!mounted) return;
        setState(() => _isSearchingAdministrativeDivisions = false);
      }

      _validateAdministrativeDivisionsName(query);
    });
  }

  /// Carga el perfil de contacto del usuario cuando se está editando
  void _loadUserContactProfile(int userId) async {
    if (!mounted) {
      return;
    }

    try {
      setState(() => _isSearchingAdministrativeDivisions = true);

      //final UserProfile profile = await fetchUserContactProfile(userId);

      final UserProfile profile = await fetchUserProfile(userId);

      if (!mounted) {
        return;
      }

      try {
        List<SearchAdministrativeDivisions> administrativeDivisions =
            await fetchSearchAdministrativeDivisionsByIdMunicipality(
              profile.contactThirdAdministrativeDivisionId,
            );

        if (!mounted) {
          return;
        }

        setState(() {
          _administrativeDivisions = administrativeDivisions;
          _isSearchingAdministrativeDivisions = false;

          if (administrativeDivisions.isNotEmpty) {
            _hasAdministrativeDivisionsLoaded = true;
            _administrativeDivisionsSearchController.text =
                administrativeDivisions.first.displayLocation;
            _selectedAdministrativeDivisionsId =
                administrativeDivisions.first.idAdministativeDivision;
          }
        });
      } catch (e) {
        Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
        if (!mounted) return;
        setState(() {
          _isSearchingAdministrativeDivisions = false;
          _hasAdministrativeDivisionsLoaded = false;
        });
      }

      setState(() {
        _identificationNumberController.text =
            profile.contactIdentificationNumber;
        _verificationDigitController.text = profile.companyVerificationDigit;
        _acronymController.text = profile.companyAcronym;
        _fullNameController.text =
            getUserId == 0
                ? '${profile.contactFirstName} ${profile.contactSecondName} ${profile.contactFirstLastName} ${profile.contactSecondLastName}'
                    .replaceAll('null', '')
                    .replaceAll(RegExp(r'\s+'), ' ')
                    .trim()
                : profile.companyFullName;
        _addressController.text = profile.contactAddress;
        _phoneController.text = profile.contactPhone;
        _mobileController.text = profile.contactMobile;
        _positionController.text = profile.contactPositionDescription;

        _selectedIdTipoPersona = profile.companyPersonTypeId;

        if (_typesList.isNotEmpty) {
          try {
            final selectedType = _typesList.firstWhere(
              (type) => type.id == profile.companyPersonTypeId,
            );
            _selectedType = selectedType.description;
            _selectedTypeId = selectedType.id;
          } catch (e) {
            Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
            _selectedType = _typesList.first.description;
            _selectedTypeId = _typesList.first.id;
          }
        }

        if (_selectedTypeId != null) {
          _loadIdentificationTypes(true, _selectedTypeId!).then((_) {
            if (_identificationTypeList.isNotEmpty) {
              try {
                final selectedIdType = _identificationTypeList.firstWhere(
                  (type) => type.id == profile.companyIdentificationTypeId,
                );
                _selectedIdentificationType = selectedIdType.description;
                _selectedIdentificationTypeId = selectedIdType.id;
              } catch (e) {
                Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
                _selectedIdentificationType =
                    _identificationTypeList.first.description;
                _selectedIdentificationTypeId =
                    _identificationTypeList.first.id;
              }
            }
          });
        }
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_textStrings.errorLoadingProfile}: ${e.toString()}',
            ),
          ),
        );
      }
    }
  }

  /// Maneja el evento de enviar el formulario
  void _onSubmitPressed() async {
    _validateAllFields();
    if (_isFormValid) {
      //rmunoz
      try {
        final requestData = {
          'idUser': getUserId,
          'usernameTercero': _username,
          //'passwordTercero': _password,
          'passwordTercero': _username,
          'emailTercero': _email,
          'idUsuarioRol': _roleId,
          'idTipoIdentificacionTercero': _identificationTypeId,
          'identificacionTercero': _idNumber,
          'primerNombreTercero': _firstName,
          'segundoNombreTercero': _secondName,
          'primerApellidoTercero': _firstLastName,
          'segundoApellidoTercero': _secondLastName,
          'idTipoPersonaEmpresa': _selectedTypeId,
          'idTipoIdentificacionEmpresa': _selectedIdentificationTypeId,
          'identificacionEmpresa': _identificationNumberController.text,
          'dvEmpresa': _verificationDigitController.text,
          'nombreCompletoEmpresa': _fullNameController.text,
          'siglaEmpresa': _acronymController.text,
          'idMunicipioContacto': _selectedAdministrativeDivisionsId,
          'direccionContacto': _addressController.text,
          'telefonoContacto': _phoneController.text,
          'celularContacto': _mobileController.text,
          'descripcionCargo': _positionController.text,
        };

        String url = '';
        if (getUserId == 0) {
          url = '${AppConst.authUrl}/registerProfile';
        } else {
          url = '${AppConst.authUrl}/updateProfile';
        }

        final response = await http.post(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(requestData),
        );

        if (response.statusCode == 200) {
          Get.snackbar(
            _textStrings.success,
            _textStrings.registrationSuccess,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );

          Get.offAllNamed(AppRoutes.login);
        } else {
          /*
          final storageService = Get.find<StorageService>();
          await storageService.clearAuthData();
*/
          final errorData = json.decode(response.body);
          Get.snackbar(
            'Error',
            errorData['message'] ?? _textStrings.registrationError,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
        final storageService = Get.find<StorageService>();
        await storageService.clearAuthData();

        Get.snackbar(
          _textStrings.connectionError,
          '${_textStrings.registrationError} ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  // 13. Métodos auxiliares
  /// Inicializa valores por defecto para el formulario
  void _initializeDefaultValues() {
    _selectedType = null;
    _selectedIdentificationType = null;
    _identificationNumberController.clear();
    _verificationDigitController.clear();
    _acronymController.clear();
    _fullNameController.clear();
    _addressController.clear();
    _phoneController.clear();
    _mobileController.clear();
    _positionController.clear();
    _administrativeDivisionsSearchController.clear();
    _administrativeDivisions = [];
    _selectedAdministrativeDivisionsId = 0;
    _administrativeDivisionsNameError = null;
    _hasAdministrativeDivisionsLoaded = false;
  }
}
