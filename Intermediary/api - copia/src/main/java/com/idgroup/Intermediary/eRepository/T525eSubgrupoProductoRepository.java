package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T525eSubgrupoProductoEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T525eSubgrupoProductoRepository extends JpaRepository<T525eSubgrupoProductoEntity, Long> {

    String SQLTABLA = "t525e_subgrupo_producto";

    boolean existsByIdNotAndIdEmpresaAndIdGrupoProductoAndCodigo(Long id, Long idEmpresa, Long idGrupoProducto, String codigo);

    boolean existsByIdNotAndIdEmpresaAndIdGrupoProductoAndDescripcion(Long id, Long idEmpresa, Long idGrupoProducto, String descripcion);

    @Query(value = "SELECT t.id, t.codigo, t.descripcion, t.id_grupo_producto, " +
            " t.id_empresa, t.id_estado_registro, t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1 " +
            " ORDER BY t.descripcion, t.codigo", nativeQuery = true)
    List<T525eSubgrupoProductoEntity> findByIdEmpresa(Long idEmpresa);

    @Query(value = "SELECT t.id, t.codigo, t.descripcion, t.id_grupo_producto, " +
            " t.id_empresa, t.id_estado_registro, t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1 " +
            " AND (?2 = 0 OR t.id_grupo_producto = ?2) " +
            " ORDER BY t.descripcion, t.codigo", nativeQuery = true)
    List<T525eSubgrupoProductoEntity> listByIdEmpresaIdGrupoProducto(Long idEmpresa, Long idGrupoProducto);
}
