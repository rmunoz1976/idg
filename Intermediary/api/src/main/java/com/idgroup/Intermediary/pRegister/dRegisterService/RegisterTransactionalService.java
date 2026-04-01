package com.idgroup.Intermediary.pRegister.dRegisterService;

import com.idgroup.Intermediary.zSeguridadJwt.mPayLoad.pResponse.ProfileRequest;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class RegisterTransactionalService {

    @Autowired
    RegisterProfileService registerProfileService;

    @Autowired
    UpdateProfileService updateProfileService;

    @Transactional(rollbackFor = Exception.class)
    public <T> ResponseEntity<GeneralValidation> registerProfile(
            ProfileRequest profileRequest) throws Exception {

        return registerProfileService.registerProfile(profileRequest);
    }

    @Transactional(rollbackFor = Exception.class)
    public <T> ResponseEntity<GeneralValidation> updateProfile(
            ProfileRequest profileRequest) throws Exception {

        return updateProfileService.updateProfile(profileRequest);
    }
}
