package com.idgroup.Intermediary.yForgotPassword;

import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.validation.constraints.Future;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDate;

@Setter
@Getter
public class EmailRequestDTO {

    @NotBlank
    private String email;

    @NotBlank
    private String verificationCode;

    @NotNull(message = "La fecha de expiración no puede ser nula")
    @Future(message = "La fecha debe ser futura")
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss.SSSSSS", timezone = "America/Bogota")
    private LocalDate verification_code_expiry;

    @NotBlank
    private String newPassword;
}
