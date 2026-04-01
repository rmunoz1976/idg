package com.idgroup.Intermediary.zEncryptDecryptData;

import com.idgroup.Intermediary.zValidation.Log;
import jakarta.annotation.PostConstruct;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.Cipher;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.util.Base64;

import static com.idgroup.Intermediary.zConstants.Constants.*;

@Component
public class AESCryptoDataUtils {

    private static String JavaDart_KEY = "";

    private static String JavaDart_INIT_VECTOR = "";

    private static String JavaDart_ALGORITHM = "";

    @Value("${AES.app.JavaDart_KEY}")
    private String key;

    @Value("${AES.app.JavaDart_INIT_VECTOR}")
    private String initVector;

    @Value("${AES.app.JavaDart_ALGORITHM}")
    private String algorithm;

    private static String getKey() {

        return JavaDart_KEY;
    }

    private static String getInitVector() {

        return JavaDart_INIT_VECTOR;
    }

    private static String getAlgorithm() {

        return JavaDart_ALGORITHM;
    }

    public static String encrypt(String value) {

        Log.debug(K_4811, new Throwable().getStackTrace()[0].getClassName());
        try {
            IvParameterSpec iv = new IvParameterSpec(getInitVector().getBytes(StandardCharsets.UTF_8));
            SecretKeySpec sSeySpec = new SecretKeySpec(getKey().getBytes(StandardCharsets.UTF_8), "AES");
            Cipher cipher = Cipher.getInstance(getAlgorithm());
            cipher.init(Cipher.ENCRYPT_MODE, sSeySpec, iv);
            byte[] encrypted = cipher.doFinal(value.getBytes());
            return Base64.getEncoder().encodeToString(encrypted);
        } catch (Exception e) {
            Log.debug(K_4812, new Throwable().getStackTrace()[0].getClassName(), e);
        }

        return null;
    }

    public static String decrypt(String encrypted, boolean throwException) throws InvalidEncryptionException {

        // Si el encriptado está desactivado, retornar el valor original
        if (!K_ENCRIPTADO) {
            return encrypted;
        }

        try {
            Log.debug(K_4813, new Throwable().getStackTrace()[0].getClassName());
            IvParameterSpec iv = new IvParameterSpec(getInitVector().getBytes(StandardCharsets.UTF_8));
            SecretKeySpec sKeySpec = new SecretKeySpec(getKey().getBytes(StandardCharsets.UTF_8), "AES");
            Cipher cipher = Cipher.getInstance(getAlgorithm());
            cipher.init(Cipher.DECRYPT_MODE, sKeySpec, iv);
            byte[] original = cipher.doFinal(Base64.getDecoder().decode(encrypted));
            return new String(original);
        } catch (Exception e) {
            if (throwException) {
                Log.debug(K_4814, new Throwable().getStackTrace()[0].getClassName(), e);
                throw new InvalidEncryptionException("La encriptación no es correcta.", e);
            } else {
                Log.debug(K_4815, new Throwable().getStackTrace()[0].getClassName(), e);
                return "La encriptación no es correcta.";
            }
        }
    }

    public static String decrypt(String encrypted) {

        // Si el encriptado está desactivado, retornar el valor original
        if (!K_ENCRIPTADO) {
            return encrypted;
        }

        try {
            Log.debug(K_4816, new Throwable().getStackTrace()[0].getClassName());
            return decrypt(encrypted, false);
        } catch (InvalidEncryptionException e) {
            // Nunca ocurrirá porque throwException es false
            Log.debug(K_4817, new Throwable().getStackTrace()[0].getClassName(), e);
            return "La desencriptación no es correcta.";
        }
    }

    public static String encryptJson(String json) {

        return encrypt(json);
    }

    public static String decryptJson(String encryptedJson) {

        return decrypt(encryptedJson);
    }

    @PostConstruct
    public void init() {

        JavaDart_KEY = this.key;
        JavaDart_INIT_VECTOR = this.initVector;
        JavaDart_ALGORITHM = this.algorithm;
    }
}
