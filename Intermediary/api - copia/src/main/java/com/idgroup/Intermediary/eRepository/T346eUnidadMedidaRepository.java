package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T346eUnidadMedidaEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T346eUnidadMedidaRepository extends JpaRepository<T346eUnidadMedidaEntity, Long> {

    String SQLTABLA = "t346e_unidad_medida";

    boolean existsByIdNotAndIdEmpresaAndCodigo(Long id, Long idEmpresa, String codigo);

    boolean existsByIdNotAndIdEmpresaAndDescripcion(Long id, Long idEmpresa, String descripcion);

    boolean existsByIdNotAndIdEmpresaAndSimbolo(Long id, Long idEmpresa, String simbolo);

    boolean existsByIdNotAndIdEmpresaAndUnidadPrincipalAndIdMagnitudMedida(Long id, Long idEmpresa, Long unidadPrincipal, Long idMagnitudMedida);

    @Query(value = "SELECT t.id, t.codigo, t.descripcion, " +
            " t.unidad_principal, t.simbolo, t.id_magnitud_medida, " +
            " t.id_empresa, t.id_estado_registro, t.id_usuario_creacion, t.fecha_creacion," +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1 " +
            " ORDER BY t.descripcion, t.codigo", nativeQuery = true)
    List<T346eUnidadMedidaEntity> findByIdEmpresa(Long idEmpresa);

    @Query(value = "SELECT t.id, t.codigo, t.descripcion, " +
            " t.unidad_principal, t.simbolo, t.id_magnitud_medida, " +
            " t.id_empresa, t.id_estado_registro, t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1 " +
            " AND (?2 = 0 OR t.id_magnitud_medida = ?2) " +
            " ORDER BY t.descripcion, t.codigo", nativeQuery = true)
    List<T346eUnidadMedidaEntity> listByIdEmpresaidMagnitudMedida(Long idEmpresa, Long idMagnitudMedida);
}

