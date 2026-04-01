import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/bases/layout/footer_page.dart';
import 'package:app/bases/widget/action_buttons.dart';
import 'package:app/bases/widget/counter_fields.dart';
import 'package:app/bases/widget/custom_dropdown.dart';
// import 'package:app/bases/widget/delete_confirmation_dialog.dart';
import 'package:app/bases/widget/message_helper.dart';
import 'package:app/bases/widget/search_field.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/presentation/options/company/company_model.dart';
import 'package:app/presentation/options/company/company_service.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:flutter/material.dart';
import 'package:app/bases/widget/base_form_page.dart';
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:app/bases/widget/form_container.dart';
import 'package:app/bases/widget/form_validators.dart';

// 2. CONSTANTES
final _textStrings = const CompanyStrings();

class CompanyPage extends StatefulWidget {
  const CompanyPage({super.key});

  @override
  State<CompanyPage> createState() => _CompanyPageState();
}

class _CompanyPageState extends State<CompanyPage> {
  final CompanyService _service = CompanyService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _identificationNumberController = TextEditingController();
  final TextEditingController _verificationDigitController = TextEditingController();
  final TextEditingController _acronymController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  // 8. Variables
  String? _identificationNumberError;
  String? _fullNameError;
  String? _idTypeError;

  CompanyModel? _editingCompany;
  List<CompanyModel> _company = [];
  List<CompanyModel> _filteredCompany = [];
  bool _isLoading = true;
  bool _isSaving = false;

  int? _selectedIdentificationTypeId;
  String? _selectedIdentificationType;
  List<String> _identificationTypes = [];
  List<IdentificationType> _identificationTypeList = [];
  bool _isLoadingIdentificationTypes = true;

  @override
  void initState() {
    super.initState();
    _loadCompany();
    _loadIdentificationTypes();
    _searchController.addListener(_filterCompany);
  }

  @override
  void dispose() {
    _identificationNumberController.dispose();
    _verificationDigitController.dispose();
    _acronymController.dispose();
    _fullNameController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      child: BaseFormPage(
        title: _textStrings.pageName,
        centerForm: false,
        form: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 0),
                  FormContainer(
                    centered: false,
                    children: [
                      SearchField(controller: _searchController, labelText: _textStrings.search, onFilter: _filterCompany),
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
                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(padding: const EdgeInsets.only(top: 20), child: _buildCompanyList()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Construye el dropdown para seleccionar el tipo de identificación
  Widget _buildIdentificationTypeDropdown() {
    if (_isLoadingIdentificationTypes) {
      return Column(children: [const CircularProgressIndicator(), const SizedBox(height: 8), Text(_textStrings.loadingIdentificationTypes)]);
    }

    if (_identificationTypes.isEmpty) {
      return Column(
        children: [const Icon(Icons.warning, color: Colors.orange), const SizedBox(height: 8), Text(_textStrings.noIdentificationTypesAvailable)],
      );
    }

    return CustomDropdown(
      label: _textStrings.idIdentificationType,
      items: _identificationTypes,
      value: _selectedIdentificationType,
      errorText: _idTypeError,
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          _selectedIdentificationType = value;
          _selectedIdentificationTypeId = _identificationTypeList.firstWhere((type) => type.description == value).id;
        });
        _validateIdType(value);
      },
      prefixIcon: Icons.credit_card,
    );
  }

  //rmunoz
  Widget _buildIdentificationNumberField() {
    return CustomTextField(
      controller: _identificationNumberController,
      label: _textStrings.identificationNumber,
      icon: Icons.numbers,
      errorText: _identificationNumberError,
      onChanged: _validateIdentificationNumber,
      maxLength: 32,
    );
  }

  Widget _buildVerificationDigitField() {
    return CustomTextField(
      controller: _verificationDigitController,
      label: _textStrings.verificationDigit,
      icon: Icons.confirmation_number,
      maxLength: 1,
    );
  }

  Widget _buildAcronymField() {
    return CustomTextField(controller: _acronymController, label: _textStrings.acronym, icon: Icons.short_text, maxLength: 64);
  }

  Widget _buildFullNameField() {
    return CustomTextField(
      controller: _fullNameController,
      label: _textStrings.fullName,
      icon: Icons.add_business,
      errorText: _fullNameError,
      onChanged: _validateFullName,
      maxLength: 512,
    );
  }

  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isSaving,
      isFormValid: _isFormValid,
      isEditing: true, // Siempre true (siempre está editando la única empresa)
      onClearPressed: _clearForm,
      onSavePressed: _saveCompany, // Siempre visible como "Actualizar"
      clearText: _textStrings.clear,
      saveText: _textStrings.update, // Renombrar botón a "Actualizar"
      updateText: _textStrings.update, // Opcional: ocultar texto redundante
    );
  }

  /*
  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isSaving,
      isFormValid: _isFormValid,
      isEditing: _editingCompany != null,
      onClearPressed: _clearForm,
      onSavePressed: _saveCompany,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }
*/

  Widget _buildCounter() {
    return ResultsCounter(count: _filteredCompany.length, resultsText: _textStrings.results);
  }

  Widget _buildCompanyList() {
    const double itemHeight = 55.0;
    final int visibleItems = 6;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_filteredCompany.isEmpty) {
      return Center(
        child: Text(_searchController.text.isEmpty ? _textStrings.noListAvailable : _textStrings.noResults, style: const TextStyle(fontSize: 16)),
      );
    }

    return Container(
      height: containerHeight,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.grey[100]),
      margin: const EdgeInsets.only(bottom: 20),
      child: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        child: ListView.builder(
          controller: _scrollController,
          itemCount: _filteredCompany.length,
          itemBuilder: (context, index) {
            final company = _filteredCompany[index];
            // Obtiene la descripción del tipo de identificación

            /* rmunoz
            
            String identificationTypeDesc = '';
                       final identificationType = _identificationTypeList.firstWhere(
              (type) => type.id == company.identificationTypeId,
              orElse:
                  () => IdentificationType(id: 0, description: '', code: ''),
            ); 
            identificationTypeDesc = identificationType.description;
*/
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                minLeadingWidth: 30,
                minVerticalPadding: 8,
                title: Text(company.fullName, style: const TextStyle(fontSize: 16)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${company.identificationNumber}${company.verificationDigit != null ? '-${company.verificationDigit}' : ''}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    if (company.acronym != null) Text('${_textStrings.acronym}: ${company.acronym}', style: const TextStyle(fontSize: 14)),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 25), onPressed: () => _editCompany(company)),
                    /*
                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                        size: 25,
                      ),
                      onPressed:
                          company.id != null
                              ? () => _deleteCompany(company.id!)
                              : null,
                    ),
                    */
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _validateIdentificationNumber(String value) {
    setState(() {
      _identificationNumberError = FormValidators.validateOkRequired(value, _textStrings.identificationRequired, minLength: 1, maxLength: 20);
    });
  }

  void _validateFullName(String value) {
    setState(() {
      _fullNameError = FormValidators.validateOkRequired(value, _textStrings.fullNameRequired, minLength: 1, maxLength: 128);
    });
  }

  void _validateIdType(String? value) {
    setState(() {
      _idTypeError = (value == null) ? _textStrings.identificationTypeRequired : null;
    });
  }

  bool get _isFormValid {
    return _idTypeError == null &&
        _identificationNumberError == null &&
        _fullNameError == null &&
        _selectedIdentificationTypeId != null &&
        _identificationNumberController.text.isNotEmpty &&
        _fullNameController.text.isNotEmpty;
  }

  void _clearForm() {
    setState(() {
      _editingCompany = null;
      _identificationNumberController.clear();
      _verificationDigitController.clear();
      _acronymController.clear();
      _fullNameController.clear();
      _selectedIdentificationType = null;
      _selectedIdentificationTypeId = null;
      _identificationNumberError = null;
      _fullNameError = null;
      _idTypeError = null;
    });
  }

  void _editCompany(CompanyModel company) {
    setState(() {
      _editingCompany = company;
      _identificationNumberController.text = company.identificationNumber;
      _verificationDigitController.text = company.verificationDigit ?? '';
      _acronymController.text = company.acronym ?? '';
      _fullNameController.text = company.fullName;
      _selectedIdentificationTypeId = company.identificationTypeId;

      final identificationType = _identificationTypeList.firstWhere(
        (type) => type.id == company.identificationTypeId,
        orElse: () => IdentificationType(id: 0, description: '', code: ''),
      );
      _selectedIdentificationType = identificationType.description;
    });
    Scrollable.ensureVisible(context);
  }

  void _filterCompany() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCompany =
          _company.where((element) {
            return element.identificationNumber.toLowerCase().contains(query) ||
                element.fullName.toLowerCase().contains(query) ||
                (element.acronym?.toLowerCase().contains(query) ?? false);
          }).toList();
    });
  }

  Future<void> _loadIdentificationTypes() async {
    try {
      setState(() => _isLoadingIdentificationTypes = true);
      final identificationTypes = await _service.fetchIdentificationTypes();
      setState(() {
        _identificationTypeList = identificationTypes;
        _identificationTypes = identificationTypes.map((type) => type.description).toList();
        _isLoadingIdentificationTypes = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoadingIdentificationTypes = false);
      MessageHelper.showError(_textStrings.errorLoadingIdentificationTypes, e.toString());
    }
  }

  Future<void> _loadCompany() async {
    try {
      setState(() => _isLoading = true);
      final company = await _service.fetchCompany();
      setState(() {
        _company = company;
        _filteredCompany = List.from(_company);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  /*
  Future<void> _saveCompany() async {
    _validateIdentification(_identificationController.text);
    _validateFullName(_fullNameController.text);
    _validateIdType(_selectedIdentificationType);

    if (!_isFormValid) return;

    setState(() => _isSaving = true);

    try {
      final company = CompanyModel(
        id: _editingCompany?.id,
        identificationTypeId: _selectedIdentificationTypeId ?? 0,
        identification: _identificationController.text,
        verificationDigit: _verificationDigitController.text.isNotEmpty ? _verificationDigitController.text : null,
        acronym: _acronymController.text.isNotEmpty ? _acronymController.text : null,
        fullName: _fullNameController.text,
      );

      final response = _editingCompany == null ? await _service.createCompany(company) : await _service.updateCompany(company);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadCompany();
        _clearForm();
        MessageHelper.showSuccess(_textStrings.success, _editingCompany == null ? _textStrings.createdSuccess : _textStrings.updatedSuccess);
      } else {
        final errorJson = jsonDecode(response.body);
        if (errorJson is Map<String, dynamic>) errorJson.remove('detail');
        final prettyError = JsonEncoder.withIndent('  ').convert(errorJson);
        throw Exception(prettyError);
      }
    } catch (e) {
      ErrorLogger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      MessageHelper.showError(_textStrings.errorSaving, e.toString());
    } finally {
      setState(() => _isSaving = false);
    }
  }
*/

  Future<void> _saveCompany() async {
    // Validaciones del formulario
    _validateIdentificationNumber(_identificationNumberController.text);
    _validateFullName(_fullNameController.text);
    _validateIdType(_selectedIdentificationType);

    if (!_isFormValid) return;

    // Si no hay una empresa en edición, muestra error y no continúa
    if (_editingCompany == null) {
      MessageHelper.showError(
        _textStrings.errorSaving,
        "Only editing of the existing company is allowed.", // Mensaje personalizado
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final company = CompanyModel(
        id: _editingCompany!.id, // Aseguramos que id no sea null (ya que _editingCompany != null)
        identificationTypeId: _selectedIdentificationTypeId ?? 0,
        identificationNumber: _identificationNumberController.text,
        verificationDigit: _verificationDigitController.text.isNotEmpty ? _verificationDigitController.text : null,
        acronym: _acronymController.text.isNotEmpty ? _acronymController.text : null,
        fullName: _fullNameController.text,
      );

      // Solo llama a updateCompany (eliminamos createCompany)
      final response = await _service.updateCompany(company);

      if (response.statusCode == 200) {
        _loadCompany();
        _clearForm();
        MessageHelper.showSuccess(
          _textStrings.success,
          _textStrings.updatedSuccess, // Mensaje de actualización exitosa
        );
      } else {
        final errorJson = jsonDecode(response.body);
        if (errorJson is Map<String, dynamic>) errorJson.remove('detail');
        final prettyError = JsonEncoder.withIndent('  ').convert(errorJson);
        throw Exception(prettyError);
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      MessageHelper.showError(_textStrings.errorSaving, e.toString());
    } finally {
      setState(() => _isSaving = false);
    }
  }

  /*
  Future<void> _deleteCompany(int id) async {
    final confirmed = await showDeleteConfirmationDialog(
      pageName: _textStrings.pageName,
    );
    if (confirmed != true) return;

    try {
      final response = await _service.deleteCompany(id);
      if (response.statusCode == 200) {
        _loadCompany();
        MessageHelper.showSuccess(
          _textStrings.success,
          _textStrings.deletedSuccess,
        );
      } else {
        throw Exception('${_textStrings.deletedError} ${response.statusCode}');
      }
    } catch (e) {
      ErrorLogger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      MessageHelper.showError(_textStrings.errorDeleting, e.toString());
    }
  }
*/
}
