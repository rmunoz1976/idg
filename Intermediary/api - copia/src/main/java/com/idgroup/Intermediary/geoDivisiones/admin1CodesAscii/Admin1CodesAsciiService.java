package com.idgroup.Intermediary.geoDivisiones.admin1CodesAscii;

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
public class Admin1CodesAsciiService {

    private final Admin1CodesAsciiRepository admin1CodesAsciiRepository;

    public Admin1CodesAsciiService(EntityManager entityManager, Admin1CodesAsciiRepository admin1CodesAsciiRepository) {
        this.admin1CodesAsciiRepository = admin1CodesAsciiRepository;
    }

    @Transactional
    public void importAdmin1CodesAscii() {
        String filePath = "C:\\idg\\Intermediary\\datos\\divisiones\\02admin1CodesASCII.txt";
        log.info("Iniciando importación de códigos admin1 desde: {}", filePath);

        final int JPA_BATCH_SIZE = 1000; // Debe coincidir con hibernate.jdbc.batch_size
        long startTime = System.currentTimeMillis();

        try {
            int totalImported = processFile(filePath, JPA_BATCH_SIZE);

            long totalTime = (System.currentTimeMillis() - startTime) / 1000;
            log.info("Importación completada. Total códigos admin1 importados: {} en {} segundos ({} registros/segundo)",
                    totalImported,
                    totalTime,
                    totalTime > 0 ? totalImported / totalTime : "N/A");
        } catch (Exception e) {
            log.error("Error en importación de códigos admin1", e);
            throw new RuntimeException("Error en importación de códigos admin1", e);
        }
    }

    private int processFile(String filePath, int batchSize) {
        List<Admin1CodesAsciiEntity> batch = new ArrayList<>(batchSize);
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
                if (isFirstLine && (nextLine[0].equals("code") || nextLine[0].equals("#code"))) {
                    isFirstLine = false;
                    continue;
                }

                try {
                    Admin1CodesAsciiEntity admin1Code = parseAdmin1Code(nextLine);
                    if (admin1Code != null) {
                        batch.add(admin1Code);
                    }

                    if (batch.size() >= batchSize) {
                        saveBatch(batch);
                        totalImported += batch.size();
                        batch.clear();

                        // Log intermedio cada 50 registros
                        if (totalImported % 50 == 0) {
                            log.info("Progreso: {} códigos admin1 importados", totalImported);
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
    protected void saveBatch(List<Admin1CodesAsciiEntity> batch) {
        try {
            admin1CodesAsciiRepository.saveAll(batch);
            admin1CodesAsciiRepository.flush();
        } catch (Exception e) {
            log.error("Error guardando batch de {} códigos admin1", batch.size(), e);
            throw e;
        }
    }

    private Admin1CodesAsciiEntity parseAdmin1Code(String[] data) {
        try {
            if (data == null || data.length < 4) {
                throw new IllegalArgumentException("Datos insuficientes para crear Admin1Code");
            }

            Admin1CodesAsciiEntity admin1Code = new Admin1CodesAsciiEntity();

            // Campos principales
            admin1Code.setCountryAdmin1Code(truncate(data[0], 20));
            admin1Code.setAdmin1Name(truncate(data[1], 255));
            admin1Code.setAdmin1NameAscii(truncate(data[2], 255));

            // Geoname ID
            if (!data[3].isEmpty()) admin1Code.setGeonameId(Long.parseLong(data[3]));

            return admin1Code;
        } catch (Exception e) {
            log.warn("Error parseando código admin1: {}", e.getMessage());
            return null;
        }
    }

    private String truncate(String value, int maxLength) {
        if (value == null) {
            return null;
        }
        return value.length() > maxLength ? value.substring(0, maxLength) : value;
    }

    private Long safeParseLong(String value) {
        if (value == null || value.isEmpty()) {
            return null;
        }
        try {
            return Long.parseLong(value);
        } catch (NumberFormatException e) {
            log.warn("Valor numérico inválido: '{}'", value);
            return null;
        }
    }
}