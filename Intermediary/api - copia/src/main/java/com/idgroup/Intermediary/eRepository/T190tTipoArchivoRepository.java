package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T190tTipoArchivoEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface T190tTipoArchivoRepository extends JpaRepository<T190tTipoArchivoEntity, Long> {

    String SQLTABLA = "t190t_tipo_archivo";

    boolean existsByIdNotAndCodigo(Long id, String codigo);

    boolean existsByIdNotAndDescripcion(Long id, String descripcion);

    boolean existsByIdNotAndExtension(Long id, String extension);
}
