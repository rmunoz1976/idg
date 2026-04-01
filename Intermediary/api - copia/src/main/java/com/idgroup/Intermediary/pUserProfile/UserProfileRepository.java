package com.idgroup.Intermediary.pUserProfile;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface UserProfileRepository
        extends JpaRepository<UserProfileEntity, Long> {

    @Query(value = """
            SELECT
            ju.id userId, ju.username username, ju.email email, ju.id_idioma languageId,
            jur.id_rol rolId, jr.codigo rolCode,
            t.id_tipo_identificacion contactIdentificationTypeId,
            tit.codigo contactIdentificationTypeCode,
            tit.descripcion contactIdentificationTypeDescription,
            tpt.id contactPersonTypeId, tpt.codigo contactPersonTypeCode,
            t.identificacion contactIdentificationNumber,
            t.primer_nombre contactFirstName, t.segundo_nombre contactSecondName,
            t.primer_apellido contactFirstLastName, t.segundo_apellido contactSecondLastName,
            te.id_empresa companyId,
            e.id_tipo_identificacion companyIdentificationTypeId,
            tie.codigo companyIdentificationTypeCode,
            tie.descripcion companyIdentificationTypeDescription,
            tpe.id companyPersonTypeId, tpe.codigo companyPersonTypeCode,
            e.identificacion companyIdentificationNumber,
            e.dv companyVerificationDigit, e.sigla companyAcronym, e.nombre_completo companyFullName,
            tc.id_municipio companyThirdAdministrativeDivisionId,
            tc.direccion companyAddress, tc.telefono companyPhone, tc.celular companyMobile,
            tc.id_cargo companyPositionId, c.descripcion companyPositionDescription
            FROM t322e_jwt_usuario ju, t324e_jwt_usuario_rol jur, t320e_jwt_rol jr,
            t372e_contacto t, t216t_tipo_identificacion tit, t214t_tipo_persona tpt,
            t374e_empresa_contacto te,
            t330e_empresa e, t216t_tipo_identificacion tie, t214t_tipo_persona tpe,
            t376e_contacto_datos tc , t338e_cargo c
            WHERE ju.id = :userId
            AND ju.id = jur.id_usuario
            AND jur.id_rol = jr.id
            AND ju.id = t.id
            AND t.id_tipo_identificacion = tit.id
            AND tit.id_tipo_persona = tpt.id
            AND t.id = te.id_contacto
            AND te.id_empresa = e.id
            AND e.id_tipo_identificacion = tie.id
            AND tie.id_tipo_persona = tpe.id
            AND te.id_contacto = tc.id_contacto
            AND tc.id_cargo = c.id
            AND te.id_empresa = c.id_empresa
            """, nativeQuery = true)
    List<Object[]> findUserProfileById(@Param("userId") Long searchTerm);
}