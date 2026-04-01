package com.idgroup.Intermediary.aEntity;

import jakarta.persistence.*;
import lombok.*;
import org.springframework.validation.annotation.Validated;

@Entity
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Getter
@Setter
@Validated
@Table(name = T216tTipoIdentificacionEntity.TABLE_NAME)
public class T216tTipoIdentificacionEntity {

    public static final String TABLE_NAME = "t216t_tipo_identificacion";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "codigo", nullable = false)
    private String codigo;

    @Column(name = "descripcion", nullable = false)
    private String descripcion;

    @Column(name = "id_tipo_persona", nullable = false)
    private Long idTipoPersona;
}
