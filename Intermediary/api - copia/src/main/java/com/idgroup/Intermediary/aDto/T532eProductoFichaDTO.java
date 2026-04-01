package com.idgroup.Intermediary.aDto;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.idgroup.Intermediary.zEncryptDecryptData.EncryptedField;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class T532eProductoFichaDTO {

    private Long id;

    @EncryptedField
    @NotNull(message = "El ID del producto es obligatorio")
    private Long idProducto;

    @EncryptedField
    @NotBlank(message = "La descripción es obligatoria")
    private String descripcion;

    @EncryptedField
    @NotNull(message = "El ID del tipo de empaque es obligatorio")
    private Long idTipoEmpaque;

    @EncryptedField
    @NotNull(message = "El ID de la unidad de medida de dimensión es obligatorio")
    private Long idUmDimension;

    @EncryptedField
    @NotNull(message = "El valor de largo es obligatorio")
    private BigDecimal valorLargo;

    @EncryptedField
    @NotNull(message = "El valor de ancho es obligatorio")
    private BigDecimal valorAncho;

    @EncryptedField
    @NotNull(message = "El valor de altura es obligatorio")
    private BigDecimal valorAlto;

    @EncryptedField
    @NotNull(message = "El ID de la unidad de medida de masa es obligatorio")
    private Long idUmMasa;

    @EncryptedField
    @NotNull(message = "El valor de la unidad de medida de masa es obligatorio")
    private BigDecimal valorMasa;

    @EncryptedField
    @NotNull(message = "El ID de la marca es obligatorio")
    private Long idMarca;

    @EncryptedField
    @NotNull(message = "El ID del color es obligatorio")
    private Long idColor;

    @EncryptedField
    @NotNull(message = "El ID de la moneda es obligatoria")
    private Long idMoneda;

    @EncryptedField
    @NotNull(message = "El precio es obligatorio")
    private BigDecimal valorPrecio;

    @EncryptedField
    @NotNull(message = "El ID del municipio es obligatorio")
    private Long idMunicipio;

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