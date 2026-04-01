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
@Table(name = T360eMonedaEntity.TABLE_NAME)

public class T360eMonedaEntity {

    public static final String TABLE_NAME = "t360e_moneda";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id", nullable = false, unique = true)
    private Long id;

    @Column(name = "codigo", nullable = false)
    private String codigo;

    @Column(name = "descripcion", nullable = false)
    private String descripcion;

    @Column(name = "codigo_iso_4217", nullable = false)
    private String codigoIso4217;

    @Column(name = "simbolo", nullable = false)
    private String simbolo;

    @Column(name = "separador_miles", nullable = false)
    private String separadorMiles;

    @Column(name = "separador_decimales", nullable = false)
    private String separadorDecimales;

    @Column(name = "cantidad_decimales", nullable = false)
    private Long cantidadDecimales;

    @Column(name = "posicion", nullable = false)
    private String posicion;

    @Column(name = "id_country", nullable = false)
    private Long idCountry;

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
