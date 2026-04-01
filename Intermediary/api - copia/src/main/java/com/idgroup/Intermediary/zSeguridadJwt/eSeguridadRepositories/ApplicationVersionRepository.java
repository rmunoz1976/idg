package com.idgroup.Intermediary.zSeguridadJwt.eSeguridadRepositories;

import com.idgroup.Intermediary.zSeguridadJwt.aSeguridadEntities.ApplicationVersionEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

@Repository
public interface ApplicationVersionRepository extends JpaRepository<ApplicationVersionEntity, Long> {

    String SQLTABLA = "t025c_aplicacion";

    @Query(value = "SELECT version FROM " + SQLTABLA + " t", nativeQuery = true)
    String getCurrentApplicationVersion();
}