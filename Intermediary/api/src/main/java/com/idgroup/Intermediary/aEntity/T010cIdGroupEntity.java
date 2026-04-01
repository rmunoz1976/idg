package com.idgroup.Intermediary.aEntity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDate;

@Entity
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Getter
@Setter
@Table(name = T010cIdGroupEntity.TABLE_NAME)
public class T010cIdGroupEntity {

    public static final String TABLE_NAME = "t010c_idgroup";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "codigo", nullable = false)
    private String codigo;

    @Column(name = "nit", nullable = false)
    private Long nit;

    @Column(name = "dv", nullable = false)
    private String dv;

    @Column(name = "nombre_corto", nullable = false)
    private String nombreCorto;

    @Column(name = "nombre_largo", nullable = false)
    private String nombreLargo;

    @Column(name = "sigla")
    private String sigla;

    @Column(name = "fecha")
    private LocalDate fecha;
}