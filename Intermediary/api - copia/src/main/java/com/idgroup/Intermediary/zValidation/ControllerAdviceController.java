package com.idgroup.Intermediary.zValidation;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;

@ControllerAdvice
public class ControllerAdviceController {

    @ExceptionHandler({CustomException.class})
    public ResponseEntity<Object> handleGlobalException(CustomException exception) {
        return ResponseEntity.status(exception.getHttpStatus()).body(buildErrorResponse(exception));
    }

    @ExceptionHandler({Exception.class})
    public ResponseEntity<Object> handleAllExceptions(Exception exception) {
        String code = exception.getMessage() != null && exception.getMessage().startsWith("ERR")
                ? exception.getMessage()
                : "ERR9999";

        CustomException customException = new CustomException(exception, false, "system", code);
        return ResponseEntity.status(customException.getHttpStatus()).body(buildErrorResponse(customException));
    }

    private GeneralValidation buildErrorResponse(CustomException exception) {
        return GeneralValidation.builder()
                .success(exception.isSuccess())
                .action(exception.getAction())
                .code(exception.getCode())
                .key(exception.getKey())
                .description(exception.getDescription())
                .message(exception.getMessage())
                .detail(exception.getDetail())
                .build();
    }
}