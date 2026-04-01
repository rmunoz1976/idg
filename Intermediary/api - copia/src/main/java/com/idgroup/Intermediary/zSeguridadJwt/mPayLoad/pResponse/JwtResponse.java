package com.idgroup.Intermediary.zSeguridadJwt.mPayLoad.pResponse;

import com.fasterxml.jackson.annotation.JsonPropertyOrder;
import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@JsonPropertyOrder({
        "idUser",
        "username",
        "email",
        "rolesBC",
        "type",
        "token",
        "cryptopassword",
        "idEmpresa"
})
public class JwtResponse {

    private Long idUser;
    private String username;
    private String email;
    private List<String> rolesBC;
    private String type = "Bearer";
    private String token;
    private Long idEmpresa;
    private String cryptoPassword;
    private boolean success;

    public JwtResponse(Long idUser, String username, String email, List<String> rolesBC, String accessToken,
                       Long idEmpresa, String cryptoPassword, boolean success) {
        this.idUser = idUser;
        this.username = username;
        this.email = email;
        this.rolesBC = rolesBC;
        this.token = accessToken;
        this.idEmpresa = idEmpresa;
        this.cryptoPassword = cryptoPassword;
        this.success = success;
    }
}
