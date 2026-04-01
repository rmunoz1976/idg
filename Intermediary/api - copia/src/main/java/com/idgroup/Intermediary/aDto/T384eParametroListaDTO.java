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
public class T384eParametroListaDTO {

    private Long id;

    @EncryptedField
    @NotNull(message = "El ID del tipo de parámetro es obligatorio")
    private Long idParametroTipo;

    @EncryptedField
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss.SSSSSS", timezone = "America/Bogota")
    private LocalDateTime fechaInicio;

    @EncryptedField
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss.SSSSSS", timezone = "America/Bogota")
    private LocalDateTime fechaFinal;

    @EncryptedField
    @NotNull(message = "El orden es obligatorio")
    private Long orden;

    @EncryptedField
    @NotBlank(message = "El código es obligatorio")
    private String codigo;

    @EncryptedField
    @NotBlank(message = "La descripción es obligatoria")
    private String descripcion;

    @EncryptedField
    @NotBlank(message = "La referencia es obligatoria")
    private String referencia;

    @EncryptedField
    @NotNull(message = "El valor numérico es obligatorio")
    private Long valorNumerico;

    @EncryptedField
    @NotNull(message = "El valor alfanumérico es obligatorio")
    private Long valorAlfanumerico;

    @EncryptedField
    @NotNull(message = "El valor booleano es obligatorio")
    private Long valorBooleano;

    @EncryptedField
    @NotBlank(message = "el valor es obligatorio")
    private String valor;

    @EncryptedField
    @NotNull(message = "El ID de la empresa es obligatorio")
    private Long idEmpresa;

    private Long idEstadoRegistro;

    private Long idUsuarioCreacion;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss.SSSSSS", timezone = "America/Bogota")
    private LocalDateTime fechaCreacion;

    private Long idUsuarioModificacion;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss.SSSSSS", timezone = "America/Bogota")
    private LocalDateTime fechaModificacion;
}