package com.idgroup.Intermediary.aDto;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.idgroup.Intermediary.zEncryptDecryptData.EncryptedField;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.*;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@ToString
public class T376eContactoDatosDTO {

    private Long id;

    @EncryptedField
    @NotNull(message = "El ID del municipio es obligatorio")
    private Long idMunicipio;

    @EncryptedField
    @NotBlank(message = "La dirección es obligatoria")
    private String direccion;

    @EncryptedField
    private String telefono;

    @EncryptedField
    @NotBlank(message = "El número de celular es obligatorio")
    private String celular;

    @EncryptedField
    @NotNull(message = "El ID del cargo es obligatorio")
    private Long idCargo;

    @EncryptedField
    @NotNull(message = "El ID del contacto es obligatorio")
    private Long idContacto;

    private Long idEstadoRegistro;

    private Long idUsuarioCreacion;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss.SSSSSS", timezone = "America/Bogota")
    private LocalDateTime fechaCreacion;

    private Long idUsuarioModificacion;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss.SSSSSS", timezone = "America/Bogota")
    private LocalDateTime fechaModificacion;
}