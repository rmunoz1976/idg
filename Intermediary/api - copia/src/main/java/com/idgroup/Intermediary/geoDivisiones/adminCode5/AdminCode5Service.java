package com.idgroup.Intermediary.geoDivisiones.adminCode5;

import com.opencsv.CSVParser;
import com.opencsv.CSVParserBuilder;
import com.opencsv.CSVReader;
import com.opencsv.CSVReaderBuilder;
import com.opencsv.exceptions.CsvValidationException;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

@Service
@Slf4j
public class AdminCode5Service {

    private final AdminCode5Repository adminCode5Repository;

    public AdminCode5Service(EntityManager entityManager, AdminCode5Repository adminCode5Repository) {
        this.adminCode5Repository = adminCode5Repository;
    }

    @Transactional
    public void importAdminCode5() {
        String filePath = "C:\\idg\\Intermediary\\datos\\divisiones\\05adminCode5.txt"; // Ajusta la ruta según sea necesario
        log.info("Iniciando importación de códigos admin5 desde: {}", filePath);

        final int JPA_BATCH_SIZE = 1000; // Debe coincidir con hibernate.jdbc.batch_size
        long startTime = System.currentTimeMillis();

        try {
            int totalImported = processFile(filePath, JPA_BATCH_SIZE);

            long totalTime = (System.currentTimeMillis() - startTime) / 1000;
            log.info("Importación completada. Total códigos admin5 importados: {} en {} segundos ({} registros/segundo)",
                    totalImported,
                    totalTime,
                    totalTime > 0 ? totalImported / totalTime : "N/A");
        } catch (Exception e) {
            log.error("Error en importación de códigos admin5", e);
            throw new RuntimeException("Error en importación de códigos admin5", e);
        }
    }

    private int processFile(String filePath, int batchSize) {
        List<AdminCode5Entity> batch = new ArrayList<>(batchSize);
        int totalImported = 0;
        int lineNumber = 0;

        CSVParser parser = new CSVParserBuilder()
                .withSeparator('\t')
                .withIgnoreLeadingWhiteSpace(true)
                .build();

        try (CSVReader reader = new CSVReaderBuilder(
                new InputStreamReader(new FileInputStream(filePath), StandardCharsets.UTF_8))
                .withCSVParser(parser)
                .build()) {

            String[] nextLine;
            boolean isFirstLine = true;

            while ((nextLine = reader.readNext()) != null) {
                lineNumber++;

                // Saltar líneas de comentario que empiezan con #
                if (nextLine[0].startsWith("#")) {
                    continue;
                }

                // Saltar la línea de encabezados si existe
                if (isFirstLine && (nextLine[0].equals("geoname_id") || nextLine[0].equals("#geoname_id"))) {
                    isFirstLine = false;
                    continue;
                }

                try {
                    AdminCode5Entity adminCode = parseAdminCode5(nextLine);
                    if (adminCode != null) {
                        batch.add(adminCode);
                    }

                    if (batch.size() >= batchSize) {
                        saveBatch(batch);
                        totalImported += batch.size();
                        batch.clear();

                        // Log intermedio cada 50 registros
                        if (totalImported % 50 == 0) {
                            log.info("Progreso: {} códigos admin5 importados", totalImported);
                        }
                    }
                } catch (Exception e) {
                    log.warn("Error procesando línea {}: {}", lineNumber, e.getMessage());
                }
            }

            // Guardar los registros restantes del último batch
            if (!batch.isEmpty()) {
                saveBatch(batch);
                totalImported += batch.size();
            }
        } catch (IOException | CsvValidationException e) {
            log.error("Error al procesar archivo", e);
        }

        return totalImported;
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    protected void saveBatch(List<AdminCode5Entity> batch) {
        try {
            adminCode5Repository.saveAll(batch);
            adminCode5Repository.flush();
        } catch (Exception e) {
            log.error("Error guardando batch de {} códigos admin5", batch.size(), e);
            throw e;
        }
    }

    private AdminCode5Entity parseAdminCode5(String[] data) {
        try {
            if (data == null || data.length < 2) {
                throw new IllegalArgumentException("Datos insuficientes para crear AdminCode5");
            }

            AdminCode5Entity adminCode = new AdminCode5Entity();

            // Campos principales
            adminCode.setGeonameId(Long.parseLong(data[0]));
            adminCode.setAdminCode5(truncate(data[1], 20));

            return adminCode;
        } catch (Exception e) {
            log.warn("Error parseando código admin5: {}", e.getMessage());
            return null;
        }
    }

    private String truncate(String value, int maxLength) {
        if (value == null) {
            return null;
        }
        return value.length() > maxLength ? value.substring(0, maxLength) : value;
    }
}