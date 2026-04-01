package com.idgroup.Intermediary.zImportFileCsv;

import com.idgroup.Intermediary.aEntity.T382eParametroTipoEntity;
import com.idgroup.Intermediary.aEntity.T384eParametroListaEntity;
import com.idgroup.Intermediary.eRepository.T382eParametroTipoRepository;
import com.idgroup.Intermediary.eRepository.T384eParametroListaRepository;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zEnums.MsgType;
import com.idgroup.Intermediary.zValidation.DateUtils;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.GeneralValidationUtils;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.text.ParseException;
import java.time.LocalDateTime;
import java.util.Objects;

import static com.idgroup.Intermediary.zConstants.Constants.*;

@Service
public class ParametroTipoListaImportService {

    private final GeneralValidationUtils validationUtils;
    @Value("${path.import}")
    private String importPath;
    @Autowired
    private GeneralValidation generalValidation;
    @Autowired
    private T382eParametroTipoRepository t382eParametroTipoRepository;
    @Autowired
    private T384eParametroListaRepository t384eParametroListaRepository;

    @Autowired
    public ParametroTipoListaImportService(GeneralValidationUtils validationUtils) {
        this.validationUtils = validationUtils;
    }

    @Transactional
    public ResponseEntity<?> importParameterTypeAndList() throws IOException, ParseException {

        Log.debug(K_4856, this);
        logProcessStart();
        if (!shouldImportData()) {
            return processImportFile();
        }
        return buildSuccessResponse();
    }

    private void logProcessStart() {

        Log.debug(K_4856, this);
    }

    private boolean shouldImportData() {

        return (t382eParametroTipoRepository.countByParametroTipo(K_PNATURAL, K_PJURIDICO) == 2) &&
                (t384eParametroListaRepository.countByParametroLista(K_PNATURAL, K_PJURIDICO) == 2);
    }

    private ResponseEntity<?> processImportFile() throws IOException, ParseException {

        Log.debug(K_4856, this);
        String filePath = importPath + "/importar_t382eParametroTipo_t384eParametroLista.txt";
        File file = new File(filePath);
        if (!file.exists() || !file.isFile()) {
            return handleFileNotFoundError();
        }
        validateFileStructure(filePath);
        return importDataFromFile(filePath);
    }

    private ResponseEntity<?> handleFileNotFoundError() {

        Log.debug(K_4856, this);
        return buildErrorResponse();
    }

    private void validateFileStructure(String filePath) throws IOException {

        Log.debug(K_4856, this);
        try (BufferedReader reader = new BufferedReader(new FileReader(filePath))) {
            long recordNumber = 0L;
            String line;
            while ((line = reader.readLine()) != null) {
                recordNumber++;
                String[] fields = line.split(",");
                if (!isValidFieldsCount(fields.length)) {
                    throw new IllegalArgumentException("Número inesperado de campos: " +
                            fields.length + " en registro: " + recordNumber);
                }
            }
        }
    }

    private boolean isValidFieldsCount(int fieldCount) {

        return fieldCount == 3 || fieldCount == 8;
    }

    private ResponseEntity<?> importDataFromFile(String filePath) throws IOException {

        Log.debug(K_4856, this);
        LocalDateTime creationDate = LocalDateTime.parse(
                Objects.requireNonNull(DateUtils.getCurrentDateTimeByType(2)));
        try (BufferedReader reader = new BufferedReader(new FileReader(filePath))) {
            String line;
            long recordNumber = 0L;
            T382eParametroTipoEntity currentParameterType = null;
            while ((line = reader.readLine()) != null) {
                recordNumber++;
                String[] fields = line.split(",");
                if (fields.length == 3) {
                    currentParameterType = processParameterTypeRecord(fields, creationDate);
                } else if (fields.length == 8) {
                    processParameterListRecord(fields, currentParameterType, creationDate);
                } else {
                    return handleInvalidFieldCountError(fields.length, recordNumber);
                }
            }
        }
        return buildSuccessResponse();
    }

    private T382eParametroTipoEntity processParameterTypeRecord(String[] fields, LocalDateTime creationDate) {

        Log.debug(K_4856, this);
        T382eParametroTipoEntity parameterType = new T382eParametroTipoEntity();
        parameterType.setCodigo(fields[0].trim());
        parameterType.setDescripcion(fields[1].trim());
        parameterType.setTipo(fields[2].trim());
        setCommonCreationFields(parameterType, creationDate);
        t382eParametroTipoRepository.save(parameterType);
        return parameterType;
    }

    private void processParameterListRecord(String[] fields, T382eParametroTipoEntity parameterType,
                                            LocalDateTime creationDate) {

        Log.debug(K_4856, this);
        String relationType = fields[0].trim();
        Long parameterTypeId = t382eParametroTipoRepository.findByCodigo(relationType);
        if (parameterTypeId != null) {
            T384eParametroListaEntity parameterList = new T384eParametroListaEntity();
            parameterList.setIdParametroTipo(parameterTypeId);
            parameterList.setFechaInicio(creationDate);
            parameterList.setFechaFinal(null);
            parameterList.setOrden(Long.valueOf(fields[1].trim()));
            parameterList.setCodigo(fields[1].trim());
            parameterList.setDescripcion(fields[2].trim());
            parameterList.setReferencia(fields[3].trim());
            parameterList.setValorNumerico(Long.parseLong(fields[4].trim()));
            parameterList.setValorAlfanumerico(Long.valueOf(fields[5].trim()));
            parameterList.setValorBooleano(Long.valueOf(fields[6].trim()));
            parameterList.setValor(fields[7].trim());
            setCommonCreationFields(parameterList, creationDate);
            t384eParametroListaRepository.save(parameterList);
        }
    }

    private void setCommonCreationFields(Object entity, LocalDateTime creationDate) {

        Log.debug(K_4856, this);
        if (entity instanceof T382eParametroTipoEntity parameterType) {
            parameterType.setIdEmpresa(null);
            parameterType.setIdEstadoRegistro(K_ESTADO_REGISTRO_ACTIVO);
            parameterType.setIdUsuarioCreacion(null);
            parameterType.setFechaCreacion(creationDate);
            parameterType.setIdUsuarioModificacion(null);
            parameterType.setFechaModificacion(null);
        } else if (entity instanceof T384eParametroListaEntity parameterList) {
            parameterList.setIdEmpresa(null);
            parameterList.setIdEstadoRegistro(K_ESTADO_REGISTRO_ACTIVO);
            parameterList.setIdUsuarioCreacion(null);
            parameterList.setFechaCreacion(creationDate);
            parameterList.setIdUsuarioModificacion(null);
            parameterList.setFechaModificacion(null);
        }
    }

    private ResponseEntity<?> handleInvalidFieldCountError(int fieldCount, long recordNumber) {

        Log.debug(K_4856, this);
        return buildErrorResponseWithDetails(
                " Número inesperado de campos " + fieldCount +
                        ", para parámetros tipo y lista en el registro número: " + recordNumber);
    }

    private ResponseEntity<?> buildSuccessResponse() {
        return generalValidation.buildResponse(validationUtils, true, MsgType.ERR.getUpload(), MsgCode.ERR1468.getCode());
    }

    private ResponseEntity<?> buildErrorResponse() {

        return generalValidation.buildResponse(validationUtils, false, MsgType.ERR.getUpload(), MsgCode.ERR1480.getCode());
    }

    private ResponseEntity<?> buildErrorResponseWithDetails(String details) {

        return generalValidation.buildResponse(validationUtils, false, MsgType.ERR.getUpload(), MsgCode.ERR1440.getCode());
    }
}