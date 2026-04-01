package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T372eContactoEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T372eContactoRepository extends JpaRepository<T372eContactoEntity, Long> {

    String SQLTABLA = "t372e_contacto";

    boolean existsByIdNotAndIdTipoIdentificacionAndIdentificacion(
            Long id, Long idTipoIdentificacion, String identificacion);

    boolean existsByIdTipoIdentificacionAndIdentificacion(
            Long idTipoIdentificacion, String identificacion);

    @Query(value = "SELECT t216t.id, t216t.codigo, t216t.descripcion, t216t.id_tipo_persona " +
            " FROM t214t_tipo_persona t214t, t216t_tipo_identificacion t216t " +
            " WHERE t214t.codigo = ?1 " +
            " AND t214t.id = t216t.id_tipo_persona " +
            " ORDER BY t216t.descripcion", nativeQuery = true)
    List<Long> findByTipoIdentificacionContacto(String codigo);

    @Query(value = "SELECT COALESCE(MAX(t.id), 0) FROM " + SQLTABLA + " t", nativeQuery = true)
    Long findMaxId();
}
