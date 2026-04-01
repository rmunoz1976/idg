package com.idgroup.Intermediary.zValidation;

import com.idgroup.Intermediary.zEnums.MsgCode;
import jakarta.annotation.Nullable;
import lombok.Getter;
import org.springframework.http.HttpStatus;

import static com.idgroup.Intermediary.zConstants.Constants.K_8102;

@Getter
public class CustomException extends RuntimeException {
    private final HttpStatus httpStatus;
    private final boolean success;
    private final String action;
    private final String key;
    private final String description;
    private final String code;
    private final String message;
    private final String detail;

    public CustomException(@Nullable Exception exception, boolean success, String action, String code) {
        super(exception);
        if (exception == null) {
            Log.debug(K_8102, this, "CustomException");
        } else {
            Log.debug(K_8102, this, exception.getMessage());
        }

        if (action == null || action.isEmpty()) {
            throw new IllegalArgumentException("Action cannot be null or empty");
        }
        if (code == null || code.isEmpty()) {
            throw new IllegalArgumentException("Code cannot be null or empty");
        }

        // Determinar el código real del error
        String actualCode = code;
        if (exception != null && exception.getMessage() != null && exception.getMessage().startsWith("ERR")) {
            actualCode = exception.getMessage();
        }

        // Inicializar con valores por defecto
        String tmpKey = actualCode;
        String tmpDescription = "Error desconocido";
        String tmpMessage = "Error desconocido";
        String tmpDetail = "Error desconocido";

        // Intentar obtener valores de MsgCode
        try {
            MsgCode msgCode = MsgCode.valueOf(actualCode);
            tmpKey = msgCode.getKey();
            tmpDescription = msgCode.getDescription();
            tmpMessage = msgCode.getMessage();
            tmpDetail = msgCode.getDetail();
        } catch (IllegalArgumentException e) {
            // Si el código no existe, usar el mensaje de la excepción si está disponible
            if (exception != null && exception.getMessage() != null) {
                tmpDescription = exception.getMessage();
                tmpMessage = exception.getMessage();
                tmpDetail = exception.getMessage();
            }
        }

        // Asignación final a los campos
        this.key = tmpKey;
        this.description = tmpDescription;
        this.message = tmpMessage;
        this.detail = tmpDetail;
        this.code = actualCode;
        this.httpStatus = success ? HttpStatus.OK : HttpStatus.BAD_REQUEST;
        this.success = success;
        this.action = action;
    }
}