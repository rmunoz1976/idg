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
public class T525eSubgrupoProductoDTO {

    private Long id;

    @EncryptedField
    @NotBlank(message = "El código es obligatorio")
    private String codigo;

    @EncryptedField
    @NotBlank(message = "La descripción es obligatoria")
    private String descripcion;

    @EncryptedField
    @NotNull(message = "El ID del grupo de producto es obligatorio")
    private Long idGrupoProducto;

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