package com.idgroup.Intermediary.zValidation;

import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zEnums.MsgType;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.stereotype.Component;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;

import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import static com.idgroup.Intermediary.zConstants.Constants.*;

@Component
public class ExceptionHandlers {

    private final GeneralValidationUtils validationUtils;

    @Autowired
    ErrorUtils errorUtils;

    @Autowired
    GeneralValidationUtils generalValidationUtils;

    public ExceptionHandlers(GeneralValidationUtils validationUtils) {
        this.validationUtils = validationUtils;
    }

    private static String extractTextBetweenQuotes(String message) {
        Pattern pattern = Pattern.compile("'(.*?)'");
        Matcher matcher = pattern.matcher(message);
        return matcher.find() ? matcher.group(1) : "Not Found";
    }

    public ResponseEntity<GeneralValidation> handleMethodArgumentNotValidException(MethodArgumentNotValidException ex) {

        Log.debug(K_8151, this);
        String description = "";
        String message = "";
        List<FieldError> fieldErrors = ex.getBindingResult().getFieldErrors();
        int size = fieldErrors.size();

        for (int i = 0; i < size; i++) {
            FieldError fieldError = fieldErrors.get(i);
            description = "Error en campo: '" + fieldError.getField();
            message = "Field error: '" + fieldError.getField();
            if (i < size - 1) {
                description = description + "\n";
                message = message + "\n";
            }
        }

        return validationUtils.createErrorResponse(MsgCode.MEP2001, description, message, ex.getMessage(), MsgType.ERR.getJson());
    }

    public ResponseEntity<GeneralValidation> handleHttpMessageNotReadableException(HttpMessageNotReadableException ex) {

        Log.debug(K_8151, this);
        String causeMessage = ex.getMostSpecificCause().getMessage();
        String description;
        String message;

        // Si no se encuentra el token esperado
        if (causeMessage.contains("Unrecognized token '")) {
            Log.debug(K_8152, this);
            String extractedText = extractTextBetweenQuotes(ex.getMostSpecificCause().getMessage());
            description = "Falta comillas en el dato: '" + extractedText + "'.";
            message = "Missing quotation marks in data: '" + extractedText + "'.";
        }
        // Analizar el error para encontrar detalles específicos en el mensaje
        else if (causeMessage.contains("Unexpected character (")) {
            Log.debug(K_8153, this);
            String extractedText = extractTextBetweenQuotes(ex.getMostSpecificCause().getMessage());
            description = "Carácter no válido detectado: ('" + extractedText + "') donde se esperaba un valor";
            message = "Invalid character detected: ('" + extractedText + "') where a value was expected.";
        }
        // Carácter ilegal
        else if (causeMessage.contains("Illegal unquoted character ")) {
            Log.debug(K_8154, this);
            description = "El dato debe estar entre comillas";
            message = "Data must be enclosed in quotes";
        }
        // Error de deserialización (El dato enviado no es compatible con el tipo de dato)
        else if (causeMessage.contains("Cannot deserialize value of type")) {
            Log.debug(K_8155, this);
            String fieldName = extractFieldNameFromDeserializationError(ex.getMostSpecificCause().getMessage());
            description = "El tipo de dato ingresado para el campo '" + fieldName + "' no es valido.";
            message = "The data type entered for the field '" + fieldName + "' is not valid.";
        }
        // No se encuentra el } ó ] final
        else if (causeMessage.contains("Unexpected end-of-input: expected close marker for Object")) {
            Log.debug(K_8156, this);
            description = "El archivo JSON está incompleto (falta '}' o ']')";
            message = "Incomplete JSON data (missing '}' or ']')";
        } else {
            Log.debug(K_8157, this);
            description = "Error en el formato de la solicitud.";
            message = ex.getMostSpecificCause().getMessage();
        }
        return validationUtils.createErrorResponse(MsgCode.MEP2001, description, message, ex.getMessage(), MsgType.ERR.getJson());
    }

    private String extractFieldNameFromDeserializationError(String message) {
        int startIdx = message.indexOf("through reference chain:") + "through reference chain:".length();
        Pattern pattern = Pattern.compile("\\[\"(.*?)\"]");
        Matcher matcher = pattern.matcher(message.substring(startIdx).trim());
        return matcher.find() ? matcher.group(1) : "Unknown field";
    }

    public ResponseEntity<GeneralValidation> handleException(Exception exception, String tableName, String action) {

        Log.debug(K_8161, this, exception.getMessage());
        GeneralValidation generalValidation = new GeneralValidation();

        if (exception.getMessage().contains("ERR")) {
            Log.debug(K_8161, this, "CONTIENE ERR");
            return handleErrCase(generalValidation, action, exception, tableName);
        } else {
            Log.debug(K_8161, this, "NO CONTIENE ERR");
            return handleGenericErrorCase(generalValidation, action, exception, tableName);
        }
    }

    private ResponseEntity<GeneralValidation> handleErrCase(GeneralValidation generalValidation, String action,
                                                            Exception exception, String tableName) {
        Log.debug(K_8163, this);
        MsgCode messageCode = MsgCode.valueOf(exception.getMessage());
        generalValidation.setCode(messageCode.getCode());
        generalValidation.setDescription(messageCode.getDescription());
        generalValidation.setMessage(messageCode.getMessage());
        generalValidation.setDetail(messageCode.getDetail() + " " + tableName);
        return generalValidation.buildResponse(validationUtils, false, action, messageCode.getCode());
    }

    private ResponseEntity<GeneralValidation> handleGenericErrorCase(GeneralValidation generalValidation, String action,
                                                                     Exception exception, String tableName) {
        Log.debug(K_8165, this);

        String mensaje = String.valueOf(exception.getCause().getCause());
        String regex = "`[^`]+`\\.`([^`]+)`";  // El grupo 1 captura solo el nombre de la tabla  Busca texto entre  comillas simples ' ó `  backticks
        Pattern patternField = Pattern.compile(regex);
        Matcher matcherField = patternField.matcher(mensaje);


        Log.debug(K_8165, " 111111111111111111111111111111111111111111 ");

        //String tableName2 = "";
        if (matcherField.find()) {
            //tableName2 = matcherField.group(1);  // Extrae el texto entre las comillas
            Log.debug(K_8165, "tableName2: " + matcherField.group(1));
        }

        String detail = String.valueOf(exception.getCause().getCause());
        String validationError = errorUtils.validateError(detail);
        Pattern pattern = Pattern.compile("(MER\\d{3,})");
        Matcher matcher = pattern.matcher(validationError);
        if (matcher.find()) {
            ErrorUtils.ErrorHandler handler = new ErrorUtils.ErrorHandler(tableName, detail, validationError, generalValidationUtils);
            return handler.handleError(action);

        } else {
            ErrorUtils.ErrorHandler handler = new ErrorUtils.ErrorHandler(tableName, detail, validationError, generalValidationUtils);
            ResponseEntity<GeneralValidation> result = handler.handleError(action);
            GeneralValidation body = result.getBody();
            assert body != null;
            generalValidation.setCode(body.getCode());
            generalValidation.setDescription(body.getDescription());
            generalValidation.setMessage(body.getMessage());
            generalValidation.setDetail(body.getDetail());
            return generalValidation.buildResponse(validationUtils, false, action, body.getCode());
        }
    }
}

