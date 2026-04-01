package com.idgroup.Intermediary.zSeguridadJwt.eSeguridadRepositories;

import com.idgroup.Intermediary.zSeguridadJwt.aSeguridadEntities.UserEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<UserEntity, Long> {

    Optional<UserEntity> findByUsername(String username);

    Boolean existsByUsername(String username);

    Boolean existsByEmail(String email);

    @Query(value = "SELECT t.username FROM t322e_jwt_usuario t " +
            " WHERE t.email = ?1 " +
            " AND t.password = ?2 ", nativeQuery = true)
    String findByEmailPassword(String email, String password);

    @Query(value = "SELECT t.password FROM t322e_jwt_usuario t " +
            " WHERE t.email = ?1 ", nativeQuery = true)
    String findByEmail(String email);

    @Query(value = "SELECT t.id_empresa FROM t374e_empresa_contacto t " +
            " WHERE t.id_contacto = ?1 ", nativeQuery = true)
    Long findByIdUser(Long idContacto);
}
