package com.idgroup.Intermediary.zSeguridadJwt.rSecurity.dServices;

import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

import static com.idgroup.Intermediary.zConstants.Constants.K_5505;
import static com.idgroup.Intermediary.zConstants.Constants.K_5506;

public final class UserSecurityUtils {

    public static final Long INVALID_USER_ID = -1L;

    public static UserIdValidateAauthenticated getCurrentUserId() {

        Log.debug(K_5505, new Throwable().getStackTrace()[0].getClassName());
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication != null && authentication.getPrincipal() instanceof UserDetailsImpl userDetails) {
            return new UserIdValidateAauthenticated(userDetails.getId(), null); // PasswordResetEntity válido
        }
        Log.debug(K_5505, new Throwable().getStackTrace()[0].getClassName(), "Password no autenticado o no tiene ID válido");
        return new UserIdValidateAauthenticated(INVALID_USER_ID, "Password no autenticado o no tiene ID válido");
    }

    public static UserIdValidateAauthenticated validateAuthenticatedUser() throws Exception {

        Log.debug(K_5506, new Throwable().getStackTrace()[0].getClassName());
        UserIdValidateAauthenticated currentUserId = getCurrentUserId();
        if (currentUserId.hasError()) {
            throw new Exception(MsgCode.ERR7903.getCode());
        }
        return currentUserId;
    }
}