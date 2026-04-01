package com.idgroup.Intermediary.zValidation;

import java.io.*;

import static com.idgroup.Intermediary.zConstants.Constants.K_8149;

public class FileUtils {

    public static boolean updatePropertiesFile(String propertiesFilePath, String propertyKey, String newValue) {

        Log.debug(K_8149, new Throwable().getStackTrace()[0].getClassName());
        String propertiesFile = propertiesFilePath + "/application.properties";
        File file = new File(propertiesFile);
        StringBuilder updatedContent = new StringBuilder();
        boolean propertyFound = false;
        try (BufferedReader reader = new BufferedReader(new FileReader(file))) {
            String currentLine;
            while ((currentLine = reader.readLine()) != null) {
                if (currentLine.startsWith(propertyKey)) {
                    updatedContent.append(propertyKey).append("=").append(newValue).append(System.lineSeparator());
                    propertyFound = true;
                } else {
                    updatedContent.append(currentLine).append(System.lineSeparator());
                }
            }
            if (!propertyFound) {
                updatedContent.append(propertyKey).append("=").append(newValue).append(System.lineSeparator());
            }
            writeUpdatedContent(file, updatedContent.toString());
            System.setProperty(propertyKey, newValue);
            Log.debug(K_8149, new Throwable().getStackTrace()[0].getClassName(), "Properties file updated successfully.");
            return true;
        } catch (IOException e) {
            Log.debug(K_8149, new Throwable().getStackTrace()[0].getClassName() + " - " + " Error processing file: ", e);
            return false;
        }
    }

    private static void writeUpdatedContent(File file, String content) throws IOException {

        Log.debug(K_8149, new Throwable().getStackTrace()[0].getClassName());
        try (BufferedWriter writer = new BufferedWriter(new FileWriter(file))) {
            writer.write(content);
        }
    }
}
