package com.idgroup.Intermediary.yForgotPassword;

import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import static com.idgroup.Intermediary.zConstants.Constants.K_4703;

@RestController
@RequestMapping("/api/forgotpassword")
public class PasswordResetController {

    private final PasswordResetService passwordResetService;

    public PasswordResetController(PasswordResetService passwordResetService) {
        Log.debug(K_4703, this);
        this.passwordResetService = passwordResetService;
    }

    @PostMapping("/request-reset")
    public ResponseEntity<GeneralValidation> requestPasswordReset(@RequestBody EmailRequestDTO emailRequestDTO) {
        Log.debug(K_4703, this);
        return passwordResetService.sendVerificationCode(emailRequestDTO.getEmail());
    }

    @PostMapping("/verify-code")
    public ResponseEntity<GeneralValidation> verifyCode(@RequestBody EmailRequestDTO emailRequestDTO) {
        Log.debug(K_4703, this);
        return passwordResetService.verifyCode(emailRequestDTO.getEmail(), emailRequestDTO.getVerificationCode());
    }

    @PostMapping("/reset")
    public ResponseEntity<GeneralValidation> resetPassword(@RequestBody EmailRequestDTO emailRequestDTO) {
        Log.debug(K_4703, this);
        return passwordResetService.resetPassword(emailRequestDTO.getEmail(), emailRequestDTO.getVerificationCode(), emailRequestDTO.getNewPassword());
    }
}

