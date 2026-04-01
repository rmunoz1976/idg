package com.idgroup.Intermediary.aDto;

import com.idgroup.Intermediary.zEncryptDecryptData.EncryptedField;
import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class T190tTipoArchivoDTO {

    private Long id;

    @EncryptedField
    @NotBlank(message = "El código es obligatorio")
    private String codigo;

    @EncryptedField
    @NotBlank(message = "La descripción es obligatoria")
    private String descripcion;

    @EncryptedField
    @NotBlank(message = "La extensión es obligatoria")
    private String extension;
}