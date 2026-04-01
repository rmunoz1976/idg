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
@Table(name = T384eParametroListaEntity.TABLE_NAME)
public class T384eParametroListaEntity {

    public static final String TABLE_NAME = "t384e_parametro_lista";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "id_parametro_tipo", nullable = false)
    private Long idParametroTipo;

    @Column(name = "fecha_inicio", nullable = false)
    private LocalDateTime fechaInicio;

    @Column(name = "fecha_final")
    private LocalDateTime fechaFinal;

    @Column(name = "orden", nullable = false)
    private Long orden;

    @Column(name = "codigo", nullable = false)
    private String codigo;

    @Column(name = "descripcion", nullable = false)
    private String descripcion;

    @Column(name = "referencia", nullable = false)
    private String referencia;

    @Column(name = "valor_numerico", nullable = false)
    private Long valorNumerico;

    @Column(name = "valor_alfanumerico", nullable = false)
    private Long valorAlfanumerico;

    @Column(name = "valor_booleano", nullable = false)
    private Long valorBooleano;

    @Column(name = "valor", nullable = false)
    private String valor;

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
