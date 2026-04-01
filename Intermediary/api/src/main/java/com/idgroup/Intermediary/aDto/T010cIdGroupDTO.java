package com.idgroup.Intermediary.aDto;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.idgroup.Intermediary.zEncryptDecryptData.EncryptedField;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class T010cIdGroupDTO {

    private Long id;

    @EncryptedField
    @NotBlank(message = "El código es obligatorio")
    private String codigo;

    @EncryptedField
    @NotNull(message = "El NIT es obligatorio")
    private Long nit;

    @EncryptedField
    @NotBlank(message = "El dígito de verificación es obligatorio")
    private String dv;

    @EncryptedField
    @NotBlank(message = "El nombre corto es obligatorio")
    private String nombreCorto;

    @EncryptedField
    @NotBlank(message = "El nombre largo es obligatorio")
    private String nombreLargo;

    @EncryptedField
    @NotBlank(message = "La sigla es obligatoria")
    private String sigla;

    @EncryptedField
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy/MM/dd", timezone = "America/Bogota")
    private LocalDate fecha;
}