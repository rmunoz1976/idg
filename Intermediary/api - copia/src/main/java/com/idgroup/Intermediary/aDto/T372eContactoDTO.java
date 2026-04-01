package com.idgroup.Intermediary.aDto;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.idgroup.Intermediary.zEncryptDecryptData.EncryptedField;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class T372eContactoDTO {

    private Long id;

    @EncryptedField
    @NotNull(message = "El ID del tipo de identificación es obligatorio")
    private Long idTipoIdentificacion;

    @EncryptedField
    @NotBlank(message = "La identificación es obligatoria")
    private String identificacion;

    @EncryptedField
    @NotBlank(message = "El primer nombre es obligatorio")
    private String primerNombre;

    @EncryptedField
    private String segundoNombre;

    @EncryptedField
    @NotBlank(message = "El primer apellido es obligatorio")
    private String primerApellido;

    @EncryptedField
    private String segundoApellido;

    private Long idEstadoRegistro;

    private Long idUsuarioCreacion;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss.SSSSSS", timezone = "America/Bogota")
    private LocalDateTime fechaCreacion;

    private Long idUsuarioModificacion;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss.SSSSSS", timezone = "America/Bogota")
    private LocalDateTime fechaModificacion;
}