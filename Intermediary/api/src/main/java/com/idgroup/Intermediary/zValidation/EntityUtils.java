package com.idgroup.Intermediary.zValidation;

import com.idgroup.Intermediary.zEnums.MsgCode;

import java.lang.reflect.Field;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.Objects;
import java.util.Set;

import static com.idgroup.Intermediary.zConstants.Constants.K_8143;
import static com.idgroup.Intermediary.zConstants.Constants.K_8145;

public class EntityUtils {

    public static <T> boolean areEntitiesEqual(T entity1, T entity2) throws IllegalAccessException {

        Log.debug(K_8143, new Throwable().getStackTrace()[0].getClassName() + " - " + MsgCode.MER9999.getCode());
        if (!entity1.getClass().equals(entity2.getClass())) {
            return false;
        }
        final Set<String> AUDIT_FIELDS = Set.of(
                "idEstadoRegistro",
                "idUsuarioCreacion",
                "fechaCreacion",
                "idUsuarioModificacion",
                "fechaModificacion"
        );
        Field[] fields = entity1.getClass().getDeclaredFields();
        for (Field field : fields) {
            field.setAccessible(true);
            if (AUDIT_FIELDS.contains(field.getName())) {
                continue;
            }
            Object value1 = field.get(entity1);
            Object value2 = field.get(entity2);
            if (!Objects.equals(value1, value2)) {
                Log.debug(K_8143, new Throwable().getStackTrace()[0].getClassName() + " - " + MsgCode.MER9999.getCode());
                return false;
            }
        }
        return true;
    }

    public static int calculateLevenshtein(String str1, String str2) {

        int lenStr1 = str1.length();
        int lenStr2 = str2.length();
        int[][] dp = new int[lenStr1 + 1][lenStr2 + 1];
        for (int i = 0; i <= lenStr1; i++) {
            for (int j = 0; j <= lenStr2; j++) {
                if (i == 0) {
                    dp[i][j] = j;
                } else if (j == 0) {
                    dp[i][j] = i;
                } else {
                    dp[i][j] = Math.min(Math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1), dp[i - 1][j - 1] + (str1.charAt(i - 1) == str2.charAt(j - 1) ? 0 : 1));
                }
            }
        }
        return dp[lenStr1][lenStr2];
    }

    public static String generateSha256HashFromContent(byte[] content) throws NoSuchAlgorithmException {

        Log.debug(K_8145, new Throwable().getStackTrace()[0].getClassName() + " - " + MsgCode.MER9999.getCode());
        MessageDigest digest = MessageDigest.getInstance("SHA-256");
        byte[] hashBytes = digest.digest(content);
        StringBuilder hexString = new StringBuilder();
        for (byte b : hashBytes) {
            hexString.append(Integer.toHexString(0xFF & b));
            //hexString.append(String.format("%02x", b));
        }
        return hexString.toString();
    }
}
