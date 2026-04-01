package com.idgroup.Intermediary.dServiceImplement;

import com.idgroup.Intermediary.aEntity.T330eEmpresaEntity;
import com.idgroup.Intermediary.cServiceInterface.BaseEntityServiceImpl;
import com.idgroup.Intermediary.eRepository.T330eEmpresaRepository;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zSeguridadJwt.rSecurity.dServices.UserSecurityUtils;
import com.idgroup.Intermediary.zValidation.DateUtils;
import com.idgroup.Intermediary.zValidation.EntityUtils;
import com.idgroup.Intermediary.zValidation.Log;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Objects;
import java.util.Optional;

import static com.idgroup.Intermediary.zConstants.Constants.*;

@Service
public class T330eEmpresaService extends BaseEntityServiceImpl<T330eEmpresaEntity, Long, T330eEmpresaRepository> {

    @Override
    public List<T330eEmpresaEntity> findByIdEmpresa(Long idEmpresa) {
        return repository.findAll();
    }

    @Override
    public T330eEmpresaEntity convertToUpperCase(T330eEmpresaEntity t) {

        if (t.getNombreCompleto() != null) t.setNombreCompleto(t.getNombreCompleto().trim().toUpperCase());
        if (t.getSigla() != null) t.setSigla(t.getSigla().trim().toUpperCase());
        return t;
    }

    public Optional<T330eEmpresaEntity> listById(Long idu) {
        Log.debug(K_0000, this, " mensaje222222 ");
        return repository.findById(idu);
    }

    @Override
    protected void setIdToZero(T330eEmpresaEntity t) {

        t.setId(0L);
    }

    @Override
    protected void setId(T330eEmpresaEntity t, Long id) {

        t.setId(id);
    }

    @Override
    protected Long getId(T330eEmpresaEntity t) {

        return t.getId();
    }

    @Override
    protected boolean isNewEntity(Long id) {

        return id == 0L;
    }

    @Override
    protected void validateEntitySpecific(T330eEmpresaEntity t) throws Exception {
        validateEntitySpecific(t, true); // Llama a la versión con parámetro boolean
    }

    @Override
    protected void validateEntitySpecific(T330eEmpresaEntity t, boolean validateAuth) throws Exception {

        Log.debug(K_2090, this);
        //SecurityContextHolder.clearContext(); //si deseo limpiar el usuario autenticado
        Long userId = validateAuth ?
                UserSecurityUtils.validateAuthenticatedUser().userId() :
                t.getId();

        if (t.getId() > 0) {
            T330eEmpresaEntity entidadDb = repository.findById(t.getId())
                    .orElseThrow(() -> new EntityNotFoundException("Id no existe: " + t.getId()));
            if (EntityUtils.areEntitiesEqual(t, entidadDb)) {
                throw new Exception(MsgCode.ERR1141.getCode());
            }
            t.setIdEstadoRegistro(entidadDb.getIdEstadoRegistro());
            t.setIdUsuarioCreacion(entidadDb.getIdUsuarioCreacion());
            t.setFechaCreacion(entidadDb.getFechaCreacion());
            t.setIdUsuarioModificacion(userId);
            t.setFechaModificacion(LocalDateTime.parse(Objects.requireNonNull(DateUtils.getCurrentDateTimeByType(2))));
        } else {
            t.setIdEstadoRegistro(K_ESTADO_REGISTRO_ACTIVO);
            t.setIdUsuarioCreacion(userId);
            t.setFechaCreacion(LocalDateTime.parse(Objects.requireNonNull(DateUtils.getCurrentDateTimeByType(2))));
        }
        String codigoTipoPersona = repository.findByIdCodigo(t.getIdTipoIdentificacion());
        //Si es Tipo Persona Jurídica
        if (K_PJURIDICO.equals(codigoTipoPersona)) {
            // Obtener los tipos JURIDICAS permitidos
            List<Long> tiposPermitidos = repository.findByTipoIdentificacionEmpresa(K_PJURIDICO);
            // Verificar si el idTipoIdentificacion NO está en la lista de tipos JURIDICAS permitidos
            if (!tiposPermitidos.contains(t.getIdTipoIdentificacion())) {
                throw new Exception(MsgCode.ERR1128.getCode());
            }
        } else {
            //Si es Tipo Persona Natural
            if (K_PNATURAL.equals(codigoTipoPersona)) {
                if (t.getDv() == null || t.getDv().trim().isEmpty() || !(t.getDv().matches("[0-9]+"))) {
                    t.setDv("0");
                }
                // Obtener los tipos NATURALES permitidos
                List<Long> tiposPermitidos = repository.findByTipoIdentificacionEmpresa(K_PNATURAL);
                // Verificar si el idTipoIdentificacion NO está en la lista de tipos NATURALES permitidos
                if (!tiposPermitidos.contains(t.getIdTipoIdentificacion())) {
                    throw new Exception(MsgCode.ERR1127.getCode());
                }
            }
        }
        if (t.getNombreCompleto() == null || t.getNombreCompleto().trim().isEmpty()) {
            throw new Exception(MsgCode.ERR1129.getCode());
        }
        if (t.getDv() == null || t.getDv().trim().isEmpty() || !(t.getDv().matches("[0-9]+"))) {
            throw new Exception(MsgCode.ERR1131.getCode());
        }
        if (repository.existsByIdNotAndIdTipoIdentificacionAndIdentificacion(t.getId(), t.getIdTipoIdentificacion(), t.getIdentificacion())) {
            throw new Exception(MsgCode.ERR1117.getCode());
        }
    }
}
