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
@Table(name = T132tMagnitudMedidaEntity.TABLE_NAME)
public class T132tMagnitudMedidaEntity {

    public static final String TABLE_NAME = "t132t_magnitud_medida";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "codigo", nullable = false)
    private String codigo;

    @Column(name = "descripcion_es", nullable = false)
    private String descripcionEs;

    @Column(name = "descripcion_en", nullable = false)
    private String descripcionEn;
}