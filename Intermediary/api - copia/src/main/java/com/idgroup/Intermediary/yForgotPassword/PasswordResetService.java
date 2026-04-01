package com.idgroup.Intermediary.yForgotPassword;

import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zEnums.MsgType;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.GeneralValidationUtils;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.http.ResponseEntity;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.Random;

import static com.idgroup.Intermediary.zConstants.Constants.K_4713;

@Service
public class PasswordResetService {
    private static final int VERIFICATION_CODE_LENGTH = 8;
    private static final int CODE_EXPIRATION_MINUTES = 15;
    private static final String VERIFICATION_CODE_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";

    private final PasswordResetRepository passwordResetRepository;
    private final PasswordEncoder passwordEncoder;
    private final GeneralValidationUtils validationUtils;

    public PasswordResetService(
            PasswordResetRepository passwordResetRepository,
            JavaMailSender mailSender,
            PasswordEncoder passwordEncoder,
            GeneralValidationUtils validationUtils) {
        this.passwordResetRepository = passwordResetRepository;
        this.passwordEncoder = passwordEncoder;
        this.validationUtils = validationUtils;
    }

    public ResponseEntity<GeneralValidation> sendVerificationCode(String email) {

        Log.debug(K_4713, this);
        PasswordResetEntity user = findUserByEmail(email);
        String verificationCode = generateRandomStringCode();

        updateUserVerificationCode(user, verificationCode);
        // No se envía aun por que genera error
        sendVerificationEmail(email, verificationCode);
        //
        return validationUtils.createErrorResponse(MsgCode.ERR7940, null, null, null, MsgType.ERR.getOther());
    }

    private PasswordResetEntity findUserByEmail(String email) {

        Log.debug(K_4713, this);
        return passwordResetRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException(
                        String.valueOf(validationUtils.createErrorResponse(MsgCode.ERR7920, null, null, null, MsgType.ERR.getOther()))
                ));
    }

    private void updateUserVerificationCode(PasswordResetEntity user, String code) {

        Log.debug(K_4713, this);
        user.setVerificationCode(code);
        user.setVerificationCodeExpiry(LocalDateTime.now().plusMinutes(CODE_EXPIRATION_MINUTES));
        passwordResetRepository.save(user);
    }

    private String generateRandomStringCode() {

        Log.debug(K_4713, this);
        Random random = new Random();
        StringBuilder codeBuilder = new StringBuilder(VERIFICATION_CODE_LENGTH);

        for (int i = 0; i < VERIFICATION_CODE_LENGTH; i++) {
            codeBuilder.append(VERIFICATION_CODE_CHARS.charAt(random.nextInt(VERIFICATION_CODE_CHARS.length())));
        }

        return codeBuilder.toString();
    }

    private void sendVerificationEmail(String to, String code) {

        Log.debug(K_4713, this);
        SimpleMailMessage message = new SimpleMailMessage();
        message.setTo(to);
        message.setSubject("Código de verificación para cambio de contraseña");
        message.setText(buildEmailContent(code));
        // No se envía aun por que genera error
        //mailSender.send(message);
    }

    private String buildEmailContent(String code) {

        Log.debug(K_4713, this);
        return String.format(
                "Tu código de verificación es: %s%nEste código expirará en %d minutos.",
                code, CODE_EXPIRATION_MINUTES);
    }

    public ResponseEntity<GeneralValidation> verifyCode(String email, String verificationCode) {

        Log.debug(K_4713, this);
        PasswordResetEntity user = findUserByEmail(email);
        ResponseEntity<GeneralValidation> validationResponse = validateVerificationCode(user, verificationCode);

        if (validationResponse != null) {
            return validationResponse;
        }
        return validationUtils.createErrorResponse(MsgCode.ERR7950, null, null, null, MsgType.ERR.getOther());
    }

    private ResponseEntity<GeneralValidation> validateVerificationCode(PasswordResetEntity user, String verificationCode) {

        Log.debug(K_4713, this);
        if (user.getVerificationCode() == null || user.getVerificationCodeExpiry() == null) {
            return validationUtils.createErrorResponse(MsgCode.ERR7952, null, null, null, MsgType.ERR.getOther());
        }

        if (!user.getVerificationCode().equals(verificationCode)) {
            return validationUtils.createErrorResponse(MsgCode.ERR7954, null, null, null, MsgType.ERR.getOther());
        }

        if (user.getVerificationCodeExpiry().isBefore(LocalDateTime.now())) {
            return validationUtils.createErrorResponse(MsgCode.ERR7956, null, null, null, MsgType.ERR.getOther());
        }
        return null;
    }

    public ResponseEntity<GeneralValidation> resetPassword(String email, String verificationCode, String newPassword) {

        Log.debug(K_4713, this);
        PasswordResetEntity user = findUserByEmail(email);
        ResponseEntity<GeneralValidation> validationResponse = validateVerificationCode(user, verificationCode);

        if (validationResponse != null) {
            return validationResponse;
        }

        PasswordResetEntity passwordResetEntity = passwordResetRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("PasswordResetEntity no encontrado"));

        passwordResetEntity.setPassword(passwordEncoder.encode(newPassword));
        passwordResetEntity.setVerificationCode(null);
        passwordResetEntity.setVerificationCodeExpiry(null);
        passwordResetRepository.save(passwordResetEntity);
        return validationUtils.createErrorResponse(MsgCode.ERR7970, null, null, null, MsgType.ERR.getOther());
    }
}

