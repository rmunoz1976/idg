package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T532eProductoFichaEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T532eProductoFichaRepository extends JpaRepository<T532eProductoFichaEntity, Long> {

    String SQLTABLA = "t532e_producto_ficha";

    boolean existsByIdNotAndIdEmpresaAndDescripcion(Long id, Long idEmpresa, String descripcion);

    boolean existsByIdNotAndIdEmpresaAndIdProductoAndIdTipoEmpaqueAndIdUmDimension(
            Long id,
            Long idEmpresa,
            Long idProducto,
            Long idTipoEmpaque,
            Long idUmDimension);

    @Query(value = "SELECT t.id, t.descripcion, t.id_producto, t.id_tipo_empaque, t.id_um_dimension, " +
            " t.valor_largo, t.valor_ancho, t.valor_alto, t.id_um_masa, t.valor_masa, " +
            " t.id_marca, t.id_color, t.id_moneda, t.valor_precio, t.id_municipio," +
            " t.id_empresa, t.id_estado_registro, t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1 " +
            " ORDER BY t.descripcion, t.id_producto", nativeQuery = true)
    List<T532eProductoFichaEntity> findByIdEmpresa(Long idEmpresa);

    @Query(value = "SELECT t.id, t.descripcion, t.id_producto, t.id_tipo_empaque, t.id_um_dimension, " +
            " t.valor_largo, t.valor_ancho, t.valor_alto, t.id_um_masa, t.valor_masa, " +
            " t.id_marca, t.id_color, t.id_moneda, t.valor_precio, t.id_municipio," +
            " t.id_empresa, t.id_estado_registro, t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1 " +
            " AND t.id_producto = ?2 " +
            " ORDER BY t.descripcion, t.id_producto", nativeQuery = true)
    List<T532eProductoFichaEntity> listByIdEmpresaIdProducto(Long idEmpresa, Long idProducto);
}
