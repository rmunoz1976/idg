package com.idgroup.Intermediary.pRegister.eRegisterRepository;

import com.idgroup.Intermediary.aEntity.T372eContactoEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;

@Repository
public interface UpdateProfileRepository extends JpaRepository<T372eContactoEntity, Long> {

    @Modifying
    @Query(value = "UPDATE t322e_jwt_usuario SET " +
            "username = COALESCE(:username, username), " +
            "email = COALESCE(:email, email), " +
            "id_usuario_modificacion = :idUsuarioModificacion, " +
            "fecha_modificacion = :fechaModificacion " +
            "WHERE id = :id",
            nativeQuery = true)
    void updateProfileJwtUsuario(
            @Param("id") Long id,
            @Param("username") String username,
            @Param("email") String email,
            @Param("idUsuarioModificacion") Long idUsuarioModificacion,
            @Param("fechaModificacion") LocalDateTime fechaModificacion
    );

    @Modifying
    @Query(value = "UPDATE t004c_users SET " +
            "username = COALESCE(:username, username), " +
            "email = COALESCE(:email, email) " +
            "WHERE id = :id",
            nativeQuery = true)
    void updateProfileUsuario(
            @Param("id") Long id,
            @Param("username") String username,
            @Param("email") String email
    );

    @Modifying
    @Query(value = "UPDATE t372e_contacto SET " +
            "id_tipo_identificacion = COALESCE(:idTipoIdentificacion, id_tipo_identificacion), " +
            "identificacion = COALESCE(:identificacion, identificacion), " +
            "primer_nombre = COALESCE(:primerNombre, primer_nombre), " +
            "segundo_nombre = COALESCE(:segundoNombre, segundo_nombre), " +
            "primer_apellido = COALESCE(:primerApellido, primer_apellido), " +
            "segundo_apellido = COALESCE(:segundoApellido, segundo_apellido), " +
            "id_usuario_modificacion = :idUsuarioModificacion, " +
            "fecha_modificacion = :fechaModificacion " +
            "WHERE id = :id",
            nativeQuery = true)
    void updateProfileContacto(
            @Param("id") Long id,
            @Param("idTipoIdentificacion") Long idTipoIdentificacion,
            @Param("identificacion") String identificacion,
            @Param("primerNombre") String primerNombre,
            @Param("segundoNombre") String segundoNombre,
            @Param("primerApellido") String primerApellido,
            @Param("segundoApellido") String segundoApellido,
            @Param("idUsuarioModificacion") Long idUsuarioModificacion,
            @Param("fechaModificacion") LocalDateTime fechaModificacion
    );

    @Modifying
    @Query(value = "UPDATE t330e_empresa SET " +
            "id_tipo_identificacion = COALESCE(:idTipoIdentificacion, id_tipo_identificacion), " +
            "identificacion = COALESCE(:identificacion, identificacion), " +
            "dv = COALESCE(:dv, dv), " +
            "nombre_completo = COALESCE(:nombreCompleto, nombre_completo), " +
            "sigla = COALESCE(:sigla, sigla), " +
            "id_usuario_modificacion = :idUsuarioModificacion, " +
            "fecha_modificacion = :fechaModificacion " +
            "WHERE id = :id",
            nativeQuery = true)
    void updateProfileEmpresa(
            @Param("id") Long id,
            @Param("idTipoIdentificacion") Long idTipoIdentificacion,
            @Param("identificacion") String identificacion,
            @Param("dv") String dv,
            @Param("nombreCompleto") String nombreCompleto,
            @Param("sigla") String sigla,
            @Param("idUsuarioModificacion") Long idUsuarioModificacion,
            @Param("fechaModificacion") LocalDateTime fechaModificacion
    );

    @Modifying
    @Query(value = "UPDATE t376e_contacto_datos SET " +
            "id_municipio = COALESCE(:idMunicipio, id_municipio), " +
            "direccion = COALESCE(:direccion, direccion), " +
            "telefono = COALESCE(:telefono, telefono), " +
            "celular = COALESCE(:celular, celular), " +
            "id_cargo = COALESCE(:idCargoContacto, id_cargo), " +
            "id_usuario_modificacion = :idUsuarioModificacion, " +
            "fecha_modificacion = :fechaModificacion " +
            "WHERE id_contacto = :id",
            nativeQuery = true)
    void updateProfileContactoDatos(
            @Param("id") Long id,
            @Param("idMunicipio") Long idMunicipio,
            @Param("direccion") String direccion,
            @Param("telefono") String telefono,
            @Param("celular") String celular,
            @Param("idCargoContacto") Long idCargoContacto,
            @Param("idUsuarioModificacion") Long idUsuarioModificacion,
            @Param("fechaModificacion") LocalDateTime fechaModificacion
    );
}
