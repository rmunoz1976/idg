package com.idgroup.Intermediary.zEncryptDecryptData;

import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

import static com.idgroup.Intermediary.zConstants.Constants.K_4803;

@RestController
public class EncryptionController {

    @PostMapping("/api/decrypt")
    public Map<String, String> decryptData(@RequestBody Map<String, String> encryptedData) {

        Log.debug(K_4803, this);
        // Desencriptar cada campo por separado
        String codigo = AESCryptoDataUtils.decrypt(encryptedData.get("codigo"));
        String descripcion = AESCryptoDataUtils.decrypt(encryptedData.get("descripcion"));
        String extension = AESCryptoDataUtils.decrypt(encryptedData.get("extension"));
        // O si encriptaste el JSON completo:
        // Map<String, String> decryptedData = new ObjectMapper().readValue(
        //     AESCryptoUtils.decrypt(encryptedData.get("data")),
        //     new TypeReference<Map<String, String>>() {}
        // );
        return Map.of(
                "codigo", codigo,
                "descripcion", descripcion,
                "extension", extension
        );
    }

    @PostMapping("/api/encrypt")
    public Map<String, String> encryptData(@RequestBody Map<String, String> data) {

        Log.debug(K_4803, this);
        // Encriptar cada campo por separado
        String codigo = AESCryptoDataUtils.encrypt(data.get("codigo"));
        String descripcion = AESCryptoDataUtils.encrypt(data.get("descripcion"));
        String extension = AESCryptoDataUtils.encrypt(data.get("extension"));
        // O si prefieres encriptar el JSON completo:
        // String encryptedData = AESCryptoUtils.encryptJson(new ObjectMapper().writeValueAsString(data));
        assert codigo != null;
        assert descripcion != null;
        assert extension != null;
        return Map.of(
                "codigo", codigo,
                "descripcion", descripcion,
                "extension", extension
        );
    }
}