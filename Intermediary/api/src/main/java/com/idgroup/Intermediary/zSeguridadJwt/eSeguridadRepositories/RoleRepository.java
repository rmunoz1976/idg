package com.idgroup.Intermediary.zSeguridadJwt.eSeguridadRepositories;

import com.idgroup.Intermediary.zSeguridadJwt.aSeguridadEntities.RoleEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface RoleRepository extends JpaRepository<RoleEntity, Long> {

    Optional<RoleEntity> findByName(String name);

    @Query(value = "SELECT COUNT(*) FROM t003c_roles t WHERE t.name = ?1", nativeQuery = true)
    int countByRoleName(String param01);
}
