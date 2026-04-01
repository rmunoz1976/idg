package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T360eMonedaEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T360eMonedaRepository extends JpaRepository<T360eMonedaEntity, Long> {

    String SQLTABLA = "t360e_moneda";

    boolean existsByIdNotAndIdEmpresaAndCodigo(Long id, Long idEmpresa, String codigo);

    boolean existsByIdNotAndIdEmpresaAndDescripcion(Long id, Long idEmpresa, String descripcion);

    @Query(value = "SELECT t.id, t.codigo, t.codigo_iso_4217, t.descripcion, " +
            " t.simbolo, t.separador_miles, t.separador_decimales, " +
            " t.cantidad_decimales, t.posicion, t.id_country, " +
            " t.id_empresa, t.id_estado_registro, t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1 " +
            " ORDER BY t.descripcion, t.codigo", nativeQuery = true)
    List<T360eMonedaEntity> findByIdEmpresa(Long idEmpresa);
}
