package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T528eProductoEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T528eProductoRepository extends JpaRepository<T528eProductoEntity, Long> {

    String SQLTABLA = "t528e_producto";

    boolean existsByIdNotAndIdEmpresaAndCodigo(Long id, Long idEmpresa, String codigo);

    boolean existsByIdNotAndIdEmpresaAndNombreCorto(Long id, Long idEmpresa, String nombreCorto);

    boolean existsByIdNotAndIdEmpresaAndNombreLargo(Long id, Long idEmpresa, String nombreLargo);

    @Query(value = "SELECT t.id, t.codigo, t.nombre_corto, t.nombre_largo, " +
            " t.id_subgrupo_producto, t.id_empresa, " +
            " t.id_estado_registro, t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1 " +
            " ORDER BY t.nombre_corto, t.codigo", nativeQuery = true)
    List<T528eProductoEntity> findByIdEmpresa(Long idEmpresa);
}
