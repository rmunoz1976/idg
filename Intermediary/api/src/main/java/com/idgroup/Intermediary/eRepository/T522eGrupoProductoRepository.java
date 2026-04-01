package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T522eGrupoProductoEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T522eGrupoProductoRepository extends JpaRepository<T522eGrupoProductoEntity, Long> {

    String SQLTABLA = "t522e_grupo_producto";

    boolean existsByIdNotAndIdEmpresaAndCodigo(Long id, Long idEmpresa, String codigo);

    boolean existsByIdNotAndIdEmpresaAndDescripcion(Long id, Long idEmpresa, String descripcion);

    @Query(value = "SELECT t.id, t.codigo, t.descripcion, t.id_empresa, " +
            " t.id_estado_registro, t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1 " +
            " ORDER BY t.descripcion, t.codigo", nativeQuery = true)
    List<T522eGrupoProductoEntity> findByIdEmpresa(Long idEmpresa);
}
