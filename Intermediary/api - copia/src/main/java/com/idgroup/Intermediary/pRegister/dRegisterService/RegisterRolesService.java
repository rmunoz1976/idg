package com.idgroup.Intermediary.pRegister.dRegisterService;

import com.idgroup.Intermediary.pRegister.eRegisterRepository.RegisterJwtRepository;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

import static com.idgroup.Intermediary.zConstants.Constants.K_3103;
import static com.idgroup.Intermediary.zConstants.Constants.K_ESTADO_REGISTRO_ACTIVO;

@Service
public class RegisterRolesService {

    @Autowired
    GeneralValidation generalValidation;

    @Autowired
    private RegisterJwtRepository registerJwtRepository;

    public Long countAllRoles() {

        Log.debug(K_3103, this);
        return registerJwtRepository.countAllRoles();
    }

    public Long countJwtRoles() {

        Log.debug(K_3103, this);
        return registerJwtRepository.countJwtRoles();
    }

    public void deleteAllJwtRoles() {

        Log.debug(K_3103, this);
        registerJwtRepository.deleteAllJwtRoles();
    }

    public void migrateRolesToJwtSystem() {

        Log.debug(K_3103, this);
        registerJwtRepository.migrateRolesToJwtSystem();
    }

    public void migrateUserToJwtSystem(Long userId, LocalDateTime fechaCreacion)  {

        Log.debug(K_3103, this);
        registerJwtRepository.migrateUserToJwtSystem(userId, K_ESTADO_REGISTRO_ACTIVO, userId, fechaCreacion);
    }

    public void migrateUserRolesToJwtSystem(Long userId, LocalDateTime fechaCreacion)  {

        Log.debug(K_3103, this);
        registerJwtRepository.migrateUserRolesToJwtSystem(userId, K_ESTADO_REGISTRO_ACTIVO, userId, fechaCreacion);
    }
}
