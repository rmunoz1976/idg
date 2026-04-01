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
public class T536eProductoDocumentoFullDTO {

    private Long id;

    private Long idProducto;
    private String codigo;
    private String nombreCorto;
    private String descripcion;

    @EncryptedField
    @NotNull(message = "El ID de la ficha del producto es obligatorio")
    private Long idProductoFicha;

    @EncryptedField
    @NotNull(message = "El Id del tipo de archivo es obligatorio")
    private Long idTipoArchivo;

    private String base64;

    @EncryptedField
    @NotBlank(message = "El hash del archivo es obligatorio")
    private String hash;

    @EncryptedField
    @NotBlank(message = "El nombre del archivo es obligatorio")
    private String nombre;

    @EncryptedField
    @NotBlank(message = "La extensión del archivo es obligatoria")
    private String extension;

    private Long idUbicacion;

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