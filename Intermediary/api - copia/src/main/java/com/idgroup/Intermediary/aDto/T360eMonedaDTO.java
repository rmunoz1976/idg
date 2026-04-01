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
public class T360eMonedaDTO {

    private Long id;

    @EncryptedField
    @NotBlank(message = "El código es obligatorio")
    private String codigo;

    @EncryptedField
    @NotBlank(message = "La descripción es obligatoria")
    private String descripcion;

    @EncryptedField
    @NotBlank(message = "El código ISO 4217 es obligatorio")
    private String codigoIso4217;

    @EncryptedField
    @NotBlank(message = "El símbolo monetario es obligatorio")
    private String simbolo;

    @EncryptedField
    @NotBlank(message = "El separador de miles es obligatorio")
    private String separadorMiles;

    @EncryptedField
    @NotBlank(message = "El separador de decimales es obligatorio")
    private String separadorDecimales;

    @NotNull(message = "La cantidad de decimales es obligatoria")
    private Long cantidadDecimales;

    @EncryptedField
    @NotBlank(message = "La posición del símbolo es obligatoria")
    private String posicion;

    @NotNull(message = "El ID del país es obligatorio")
    private Long idCountry;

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
