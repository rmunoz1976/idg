package com.idgroup.Intermediary.zValidation;

import com.idgroup.Intermediary.zEnums.MsgCode;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Component;

import java.util.Comparator;
import java.util.Map;
import java.util.Optional;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import java.util.stream.Stream;

import static com.idgroup.Intermediary.zConstants.Constants.*;

@Component
public class ErrorUtils {

    private final Map<String, ErrorCode> ERRORES_CONOCIDOS = buildErrorCodeMap();

    private final ErrorCode ERROR_DEFAULT = new ErrorCode(MsgCode.MER9999.getCode());

    private final String DEFAULT_ERROR_MSG = ERROR_DEFAULT.errorCode() + ": " + MsgCode.MER9999.getKey();

    public String validateError(String error) {
        Log.debug(K_8101, this);

        if (error == null || error.trim().isEmpty()) {
            return DEFAULT_ERROR_MSG;
        }

        if (isErrorMER9(error)) {
            Log.debug(K_8103, this, "MER9");
            return transformMer9ErrorCode(error);
        }

        String foundKey = MsgCode.buscarKeyPorError(error);

        if (foundKey != null) {
            Log.debug(K_8105, this, "MER9");
            return findBestErrorMatch(foundKey);
        }

        Log.debug(K_8107, this, "MER9 NO ENCONTRADO. SE DEBE REGISTRAR");
        return findBestErrorMatch(error);
    }

    private boolean isErrorMER9(String error) {
        return error.contains("MER9");
    }

    private String transformMer9ErrorCode(String error) {
        try {
            Log.debug(K_8109, this);
            String modifiedError = error.charAt(0) + "RT" + error.substring(3);
            return MsgCode.valueOf(modifiedError).getKey();
        } catch (IllegalArgumentException e) {
            Log.debug(K_8111, this, " IllegalArgumentException: " + e);
            return DEFAULT_ERROR_MSG;
        } catch (Exception e) {
            Log.debug(K_8113, this, " Exception: " + e);
            return DEFAULT_ERROR_MSG;
        }
    }

    private String findBestErrorMatch(String error) {
        Log.debug(K_8115, this);
        return findBestMatch(error)
                .map(entry -> formatErrorOutput(entry.getValue(), entry.getKey()))
                .orElse(DEFAULT_ERROR_MSG);
    }

    private Optional<Map.Entry<String, ErrorCode>> findBestMatch(String error) {
        Log.debug(K_8117, this);
        return ERRORES_CONOCIDOS.entrySet().stream()
                .min(Comparator.comparingInt(entry -> EntityUtils.calculateLevenshtein(error, entry.getKey())));
    }

    private String formatErrorOutput(ErrorCode errorCode, String errorKey) {
        Log.debug(K_8119, this);
        return errorCode.errorCode() + ": " + errorKey;
    }

    private Map<String, ErrorCode> buildErrorCodeMap() {

        Log.debug(K_8121, this, "VALIDAR SI EL ERROR ESTA EN LA LISTA");
        Log.debug(K_8121, this, "VALIDAR SI EL ERROR ESTA EN LA LISTA");
        Log.debug(K_8121, this, "VALIDAR SI EL ERROR ESTA EN LA LISTA");

        return Stream.of(
                MsgCode.MER9110, MsgCode.MER9120, MsgCode.MER9121, MsgCode.MER9130,
                MsgCode.MER9131, MsgCode.MER9132, //MsgCode.MER9140,
                MsgCode.MER9141,
                MsgCode.MER9142, MsgCode.MER9143,
                MsgCode.MER9144, MsgCode.MER9145,
                MsgCode.MER9147,
                MsgCode.MER9152, MsgCode.MER9153,
                MsgCode.MER9160, MsgCode.MER9162, MsgCode.MER9171, MsgCode.MER9178
        ).collect(Collectors.toUnmodifiableMap(
                MsgCode::getKey,
                message -> new ErrorCode(message.getCode())
        ));
    }

    public record ErrorCode(String errorCode) {
    }

    static class ErrorHandler {
        private final String tableName;
        private final String errorDetail;
        private final String validationError;
        private final GeneralValidationUtils validationUtils;

        public ErrorHandler(String tableName, String errorDetail, String validationError, GeneralValidationUtils validationUtils) {
            this.tableName = tableName;
            this.errorDetail = errorDetail;
            this.validationError = validationError;
            this.validationUtils = validationUtils;
        }

        public String extractBetweenSingleQuotes(String input, int occurrence) {

            Log.debug(K_8123, this);
            if (input == null || occurrence < 1) {
                return null;
            }
            Pattern pattern = Pattern.compile("'(.*?)'");
            Matcher matcher = pattern.matcher(input);
            int count = 0;
            while (matcher.find()) {
                count++;
                if (count == occurrence) {
                    return matcher.group(1);
                }
            }
            return null;
        }

        public ResponseEntity<GeneralValidation> handleError(String action) {

            Log.debug(K_8125, this);
            if (validationError.contains(MsgCode.MER9132.getCode())) {
                return handleFieldTooLongError(action);

            /*} else if (validationError.contains(MsgCode.MER9140.getCode())) {
                return handleForeignKeyConstraintError(action);*/

            } else if (validationError.contains(MsgCode.MER9142.getCode())) {
                return handleForeignKeyConstraintError(action);
            } else if (validationError.contains(MsgCode.MER9145.getCode())) {
                return handleForeignKeyConstraintError(action);
            } else if (validationError.contains(MsgCode.MER9147.getCode())) {
                return handleColumnCannotBeNull(action);
            } else if (validationError.contains(MsgCode.MER9171.getCode())) {
                return handleFieldNotFoundError(action);
            } else if (validationError.contains(MsgCode.MER9143.getCode())) {
                return handleForeignKeyDeleteError(action);
            } else if (validationError.contains(MsgCode.MER9178.getCode())) {
                return handleStructureNotFoundError(action);
            } else if (validationError.contains(MsgCode.MER9144.getCode())) {
                return handleDuplicateData(action);
            } else if (validationError.contains(MsgCode.MER9153.getCode())) {
                return handleFieldNotDefinedError(action);
            } else {
                return handleNotFoundMER(action);
            }
        }

        private ResponseEntity<GeneralValidation> handleFieldTooLongError(String action) {

            Log.debug(K_8127, this, MsgCode.MER9132.getCode());
            String fieldName = extractBetweenSingleQuotes(errorDetail, 1);
            String description = MsgCode.MER9132.getDescription() + " " + fieldName;
            String message = MsgCode.MER9132.getMessage() + " " + fieldName;
            return validationUtils.createErrorResponse(MsgCode.MER9132, description, message, errorDetail, action);
        }

//rmunoz

        private ResponseEntity<GeneralValidation> handleColumnCannotBeNull(String action) {
            Log.debug(K_8129, this, MsgCode.MER9147.getCode());
            Log.debug(K_8129, " 333333333333333333333333333 ");

            // Buscar el texto entre comillas simples
            Pattern pattern = Pattern.compile("'(.*?)'");
            Matcher matcher = pattern.matcher(errorDetail);
            String referencedField = "";

            if (matcher.find()) {
                referencedField = matcher.group(1); // Esto obtendrá "id_ubicacion" en tu ejemplo
            }

            String detail = "Referenced Field: " + referencedField;
            return validationUtils.createErrorResponse(MsgCode.MER9147, referencedField, referencedField, detail, action);
        }

        private ResponseEntity<GeneralValidation> handleForeignKeyConstraintError(String action) {

            Log.debug(K_8129, this, MsgCode.MER9142.getCode());

            Log.debug(K_8129, " 22222222222222222222222222222222222 ");

            String[] parts = errorDetail.split("`");
            String dbName = parts[1];
            String affectedTable = parts[3];
            String constraint = errorDetail.split("CONSTRAINT `")[1].split("`")[0];
            String referencedTable = errorDetail.split("REFERENCES `")[1].split("`")[0];
            String foreignKey = referencedTable + " - " + errorDetail.split("FOREIGN KEY ")[1].split("`")[1];
            String referencedField = parts[5];
            String crud = errorDetail.split("ON UPDATE ")[1];

            String detail = "DB: " + dbName + " - " +
                    "Affected Table: " + affectedTable + " - " +
                    "Constraint: " + constraint + " - " +
                    "Foreign Key: " + foreignKey + " - " +
                    "Referenced Table: " + referencedTable + " - " +
                    "Referenced Field: " + referencedField + " - " +
                    "Action: " + crud + " - " +
                    "Solution: The data in field " + foreignKey +
                    " doesn't exist in table " + referencedTable +
                    ". You must create the data in the corresponding parent table.";

            return validationUtils.createErrorResponse(MsgCode.MER9142, foreignKey, foreignKey, detail, action);
        }

        private ResponseEntity<GeneralValidation> handleFieldNotFoundError(String action) {

            Log.debug(K_8131, this, MsgCode.MER9171.getCode());
            String fieldPath = extractBetweenSingleQuotes(errorDetail, 1);

            String fieldName = (fieldPath != null && fieldPath.contains("."))
                    ? fieldPath.substring(fieldPath.indexOf('.') + 1)
                    : null;

            String description;
            String message;
            if (errorDetail.contains("where clause")) {
                description = "Error: Campo: '" + fieldName + "' no existe en la Tabla: " + tableName;
                message = "Error: Field: '" + fieldName + "' does not exist in Table: " + tableName;
            } else {
                description = "Error: Campo: '" + fieldName + "' no existe en la Entidad: " + tableName;
                message = "Error: Field: '" + fieldName + "' does not exist in Entity: " + tableName;
            }

            return validationUtils.createErrorResponse(MsgCode.MER9171, description, message, errorDetail, action);
        }

        private ResponseEntity<GeneralValidation> handleStructureNotFoundError(String action) {

            Log.debug(K_8133, this, MsgCode.MER9178.getCode());
            String fieldPath = extractBetweenSingleQuotes(errorDetail, 1);
            String structureName = (fieldPath != null && fieldPath.contains(".") && fieldPath.indexOf('.') < fieldPath.length() - 1)
                    ? fieldPath.substring(fieldPath.indexOf('.') + 1)
                    : null;

            String description = "Tabla: '" + structureName + "' no existe.";
            String message = "Structure: '" + structureName + "' does not exist.";

            return validationUtils.createErrorResponse(MsgCode.MER9178, description, message, errorDetail, action);
        }

        private ResponseEntity<GeneralValidation> handleForeignKeyDeleteError(String action) {

            Log.debug(K_8135, this, MsgCode.MER9143.getCode());
            String[] parts = errorDetail.split("`");
            String dbName = parts[1];
            String affectedTable = errorDetail.split("REFERENCES `")[1].split("`")[0];
            String constraint = errorDetail.split("CONSTRAINT `")[1].split("`")[0];
            String foreignKey = errorDetail.split("FOREIGN KEY ")[1].split("`")[1];
            String referencedTable = parts[3];
            String referencedField = parts[5];
            String crud = errorDetail.split("ON UPDATE ")[1];

            String detail = "DB: " + dbName + " - " +
                    "Affected Table: " + affectedTable + " - " +
                    "Constraint: " + constraint + " - " +
                    "Foreign Key: " + foreignKey + " - " +
                    "Referenced Table: " + referencedTable + " - " +
                    "Referenced Field: " + referencedField + " - " +
                    "Action: " + crud + " - " +
                    "Solution: The data in field " + foreignKey +
                    " exists in table " + referencedTable +
                    ". You must delete the data in the corresponding child table.";

            return validationUtils.createErrorResponse(MsgCode.MER9143, foreignKey, foreignKey, detail, action);
        }

        private ResponseEntity<GeneralValidation> handleDuplicateData(String action) {

            Log.debug(K_8137, this, MsgCode.MER9144.getCode());
            String data = extractBetweenSingleQuotes(errorDetail, 1);
            String constraint = extractBetweenSingleQuotes(errorDetail, 2);

            String description = "Dato: '" + data + "' Constraint: '" + constraint + "'";
            String message = "Data: '" + data + "' Constraint: '" + constraint + "'";

            return validationUtils.createErrorResponse(MsgCode.MER9144, description, message, errorDetail, action);
        }

        private ResponseEntity<GeneralValidation> handleFieldNotDefinedError(String action) {

            Log.debug(K_8139, this, MsgCode.MER9153.getCode());
            String fieldName = extractBetweenSingleQuotes(errorDetail, 1);
            String description = "Campo: '" + fieldName + "' no está definido in la Entidad.";
            String message = "Field: '" + fieldName + "' is not defined in the Entity.";

            return validationUtils.createErrorResponse(MsgCode.MER9153, description, message, errorDetail, action);
        }

        private ResponseEntity<GeneralValidation> handleNotFoundMER(String action) {

            Log.debug(K_8141, this, MsgCode.MER9999.getCode());
            return validationUtils.createErrorResponse(MsgCode.MER9999, null, null, null, action);
        }
    }
}
