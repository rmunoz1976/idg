package com.idgroup.Intermediary.aEntity;

import jakarta.persistence.*;
import lombok.*;
import org.springframework.validation.annotation.Validated;

import java.time.LocalDateTime;

@Entity
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Getter
@Setter
@Validated
@Table(name = T352eColorEntity.TABLE_NAME)
public class T352eColorEntity {

    public static final String TABLE_NAME = "t352e_color";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "codigo", nullable = false)
    private String codigo;

    @Column(name = "descripcion", nullable = false)
    private String descripcion;

    @Column(name = "rojo", nullable = false)
    private Long rojo;

    @Column(name = "verde", nullable = false)
    private Long verde;

    @Column(name = "azul", nullable = false)
    private Long azul;

    @Column(name = "id_empresa", nullable = false)
    private Long idEmpresa;

    @Column(name = "id_estado_registro", nullable = false)
    private Long idEstadoRegistro;

    @Column(name = "id_usuario_creacion", nullable = false)
    private Long idUsuarioCreacion;

    @Column(name = "fecha_creacion", nullable = false)
    private LocalDateTime fechaCreacion;

    @Column(name = "id_usuario_modificacion", nullable = false)
    private Long idUsuarioModificacion;

    @Column(name = "fecha_modificacion", nullable = false)
    private LocalDateTime fechaModificacion;
}

