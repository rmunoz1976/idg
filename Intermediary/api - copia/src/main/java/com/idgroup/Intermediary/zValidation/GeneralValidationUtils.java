package com.idgroup.Intermediary.zValidation;

import com.idgroup.Intermediary.zEnums.MsgCode;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Component;

@Component
public class GeneralValidationUtils {

    public ResponseEntity<GeneralValidation> buildFinalResponse(
            boolean success, String action, String code,
            String description, String message, String detail) {

        HttpStatus status = success ? HttpStatus.OK : HttpStatus.BAD_REQUEST;

        return ResponseEntity.status(status).body(
                GeneralValidation.builder()
                        .success(success)
                        .action(action)
                        .code(code)
                        .key(resolveMsgCodeKey(code))
                        .description(description)
                        .message(message)
                        .detail(detail)
                        .build());
    }

    private String resolveMsgCodeKey(String code) {
        try {
            return MsgCode.valueOf(code).getKey();
        } catch (IllegalArgumentException e) {
            return "";
        }
    }

    public ResponseEntity<GeneralValidation> createErrorResponse(MsgCode msgCode, String description,
                                                                 String message, String detail, String action) {

        GeneralValidation validation = GeneralValidation.builder()
                .code(msgCode.getCode())
                .description(buildMessage(msgCode.getDescription(), description))
                .message(buildMessage(msgCode.getMessage(), message))
                .detail(detail != null ? detail : msgCode.getDetail())
                .build();

        return validation.buildResponse(this, false, action, msgCode.getCode());
    }

    private String buildMessage(String baseMessage, String additional) {
        return baseMessage + (additional != null ? " " + additional : "");
    }
}