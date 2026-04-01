package com.idgroup.Intermediary.pRegister.eRegisterRepository;

import com.idgroup.Intermediary.pRegister.bRegisterEntity.RegisterJwtRolEntity;
import jakarta.transaction.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;

@Repository
public interface RegisterJwtRepository extends JpaRepository<RegisterJwtRolEntity, Long> {

    @Query(value = "SELECT t.name FROM t003c_roles t WHERE t.id = ?1", nativeQuery = true)
    String existNameRolById(Long id);

    @Query(value = "SELECT COUNT(*) FROM t003c_roles", nativeQuery = true)
    Long countAllRoles();

    @Query(value = "SELECT COUNT(*) FROM t003c_roles WHERE name IN ("
            + "'ROLE_MASTER', 'ROLE_ADMINISTRATOR', 'ROLE_TRANSACTIONAL', "
            + "'ROLE_EXPORT', 'ROLE_IMPORT', 'ROLE_EXPLORER', "
            + "'ROLE_STANDARD') ", nativeQuery = true)
    Long countEssentialRoles();

    @Query(value = "SELECT COUNT(*) FROM t320e_jwt_rol", nativeQuery = true)
    Long countJwtRoles();

    @Modifying(clearAutomatically = true, flushAutomatically = true)
    @Transactional
    @Query(value = "DELETE FROM t320e_jwt_rol", nativeQuery = true)
    void deleteAllJwtRoles();

    // Realizar el INSERT desde t003c_roles a t320e_jwt_rol
    @Modifying
    @Transactional
    @Query(value = "INSERT INTO t320e_jwt_rol (id, codigo) " +
            "SELECT id, name FROM t003c_roles ORDER BY id", nativeQuery = true)
    void migrateRolesToJwtSystem();

    // Realizar el INSERT desde t004c_users a t322e_jwt_usuario
    @Modifying
    @Transactional
    @Query(value = "INSERT INTO t322e_jwt_usuario (" +
            "id, username, password, email, token, id_idioma, " +
            "verification_code, verification_code_expiry, id_estado_registro, id_usuario_creacion, fecha_creacion) " +
            "SELECT " +
            "id, username, password, email, password, 1, " +
            "null, null, ?2, ?3, ?4 " +
            "FROM t004c_users WHERE id = ?1", nativeQuery = true)
    void migrateUserToJwtSystem(Long userId, Long estadoRegistro, Long usuarioCreacion, LocalDateTime fechaCreacion);

    @Query(value = "SELECT token FROM t322e_jwt_usuario WHERE id >= 25 and username = 'lando'"
            , nativeQuery = true)
    String validarSQLToken();

    @Modifying
    @Transactional
    @Query(value = "UPDATE t322e_jwt_usuario SET id_idioma = ?1 " +
            "WHERE id = ?2 ", nativeQuery = true)
    void UpdateUserJwtLanguage(Long idIdioma, Long userId);

    // Realizar el INSERT desde t005c_user_roles a t324e_jwt_usuario_rol
    @Modifying
    @Transactional
    @Query(value = "INSERT INTO t324e_jwt_usuario_rol (id, id_usuario, id_rol, " +
            "id_estado_registro, id_usuario_creacion, fecha_creacion) " +
            "SELECT id_user, id_user, id_role, " +
            "?2, ?3, ?4 FROM t005c_user_roles WHERE id_user = ?1", nativeQuery = true)
    void migrateUserRolesToJwtSystem(Long userId, Long estadoRegistro, Long usuarioCreacion, LocalDateTime fechaCreacion);

    // Actualiza el token del usuario
    @Transactional
    @Modifying
    @Query(value = "UPDATE t322e_jwt_usuario t SET t.token = ?1 " +
            "WHERE t.username = ?2 AND t.password = ?3 AND t.email = ?4", nativeQuery = true)
    void updateUserToken(String token, String username, String password, String email);
}
