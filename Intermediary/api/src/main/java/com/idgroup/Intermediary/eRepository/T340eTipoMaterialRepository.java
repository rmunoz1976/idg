package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T340eTipoMaterialEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T340eTipoMaterialRepository extends JpaRepository<T340eTipoMaterialEntity, Long> {

    String SQLTABLA = "t340e_tipo_material";

    boolean existsByIdNotAndIdEmpresaAndCodigo(Long id, Long idEmpresa, String codigo);

    boolean existsByIdNotAndIdEmpresaAndDescripcion(Long id, Long idEmpresa, String descripcion);

    @Query(value = "SELECT t.id, t.codigo, t.descripcion, t.id_empresa, t.id_estado_registro," +
            " t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1" +
            " ORDER BY t.descripcion, t.codigo", nativeQuery = true)
    List<T340eTipoMaterialEntity> findByIdEmpresa(Long idEmpresa);

    @Query(value = "SELECT t.id, t.codigo, t.descripcion, t.id_empresa, t.id_estado_registro," +
            " t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t " +
            " WHERE t.id_empresa = ?1 " +
            " AND (?2 = 0 OR t.id = ?2) " +
            " ORDER BY t.descripcion, t.codigo", nativeQuery = true)
    List<T340eTipoMaterialEntity> findByEmpresaAndTipoMaterial(Long idEmpresa, Long id);
}
