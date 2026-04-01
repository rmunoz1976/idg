package com.idgroup.Intermediary.aEntity;

import jakarta.persistence.*;
import lombok.*;
import org.springframework.validation.annotation.Validated;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Getter
@Setter
@Validated
@Table(name = T532eProductoFichaEntity.TABLE_NAME)
public class T532eProductoFichaEntity {

    public static final String TABLE_NAME = "t532e_producto_ficha";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "id_producto", nullable = false)
    private Long idProducto;

    @Column(name = "descripcion", nullable = false)
    private String descripcion;

    @Column(name = "id_tipo_empaque", nullable = false)
    private Long idTipoEmpaque;

    @Column(name = "id_um_dimension", nullable = false)
    private Long idUmDimension;

    @Column(name = "valor_largo", nullable = false)
    private BigDecimal valorLargo;

    @Column(name = "valor_ancho", nullable = false)
    private BigDecimal valorAncho;

    @Column(name = "valor_alto", nullable = false)
    private BigDecimal valorAlto;

    @Column(name = "id_um_masa", nullable = false)
    private Long idUmMasa;

    @Column(name = "valor_masa", nullable = false)
    private BigDecimal valorMasa;

    @Column(name = "id_marca", nullable = false)
    private Long idMarca;

    @Column(name = "id_color", nullable = false)
    private Long idColor;

    @Column(name = "id_moneda", nullable = false)
    private Long idMoneda;

    @Column(name = "valor_precio", nullable = false)
    private BigDecimal valorPrecio;

    @Column(name = "id_municipio", nullable = false)
    private Long idMunicipio;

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

