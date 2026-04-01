package com.idgroup.Intermediary.zSeguridadJwt.rSecurity.dServices;

public record UserIdValidateAauthenticated(Long userId, String errorMessage) {

    public boolean hasError() {

        return errorMessage != null;
    }
}
