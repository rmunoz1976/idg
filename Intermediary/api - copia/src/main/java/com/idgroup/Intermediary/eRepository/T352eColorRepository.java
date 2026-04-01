package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T352eColorEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T352eColorRepository extends JpaRepository<T352eColorEntity, Long> {

    String SQLTABLA = "t352e_color";

    boolean existsByIdNotAndIdEmpresaAndCodigo(Long id, Long idEmpresa, String codigo);

    boolean existsByIdNotAndIdEmpresaAndDescripcion(Long id, Long idEmpresa, String descripcion);

    /*
    boolean existsByIdEmpresaAndRojoAndVerdeAndAzul(Long idEmpresa, Long rojo, Long verde, Long azul);
*/

    boolean existsByIdNotAndIdEmpresaAndRojoAndVerdeAndAzul(
            Long id,
            Long idEmpresa,
            Long rojo,
            Long verde,
            Long azul);

    @Query(value = "SELECT t.id, t.codigo, t.descripcion, " +
            " t.rojo, t.verde, t.azul, " +
            " t.id_empresa, t.id_estado_registro, t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1 " +
            " ORDER BY t.descripcion, t.codigo ", nativeQuery = true)
    List<T352eColorEntity> findByIdEmpresa(Long idEmpresa);
}
