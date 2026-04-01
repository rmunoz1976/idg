package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T342eTipoEmpaqueEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T342eTipoEmpaqueRepository extends JpaRepository<T342eTipoEmpaqueEntity, Long> {

    String SQLTABLA = "t342e_tipo_empaque";

    boolean existsByIdNotAndIdEmpresaAndIdTipoMaterialAndCodigo(
            Long id, Long idEmpresa, Long idTipoMaterial, String codigo);

    boolean existsByIdNotAndIdEmpresaAndIdTipoMaterialAndDescripcion(
            Long id, Long idEmpresa, Long idTipoMaterial, String descripcion);

    @Query(value = "SELECT t.id, t.codigo, t.descripcion, t.id_tipo_material, t.id_empresa, " +
            " t.id_estado_registro, t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1 " +
            " ORDER BY t.descripcion, t.codigo", nativeQuery = true)
    List<T342eTipoEmpaqueEntity> findByIdEmpresa(Long idEmpresa);

    @Query(value = "SELECT t342e.id, t342e.codigo, t342e.descripcion, " +
            " t342e.id_tipo_material, t340e.descripcion tm_descripcion, " +
            " t342e.id_empresa, t342e.id_estado_registro, " +
            " t342e.id_usuario_creacion, t342e.fecha_creacion, " +
            " t342e.id_usuario_modificacion, t342e.fecha_modificacion " +
            " FROM t342e_tipo_empaque t342e, t340e_tipo_material t340e " +
            " WHERE t342e.id_empresa = ?1 " +
            " AND t342e.id_tipo_material = t340e.id " +
            " AND t342e.id_empresa = t340e.id_empresa " +
            " AND (?2 = 0 OR t342e.id_tipo_material = ?2) " +
            " ORDER BY t342e.descripcion, t342e.codigo", nativeQuery = true)
    List<T342eTipoEmpaqueEntity> listByIdEmpresaIdTipoMaterial(Long idEmpresa, Long idTipoMaterial);
}
