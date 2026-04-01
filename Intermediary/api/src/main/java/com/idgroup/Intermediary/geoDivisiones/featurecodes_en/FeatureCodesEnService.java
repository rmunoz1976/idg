package com.idgroup.Intermediary.geoDivisiones.featurecodes_en;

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
public class FeatureCodesEnService {

    private final FeatureCodesEnRepository featureCodesEnRepository;

    public FeatureCodesEnService(EntityManager entityManager, FeatureCodesEnRepository featureCodesEnRepository) {
        this.featureCodesEnRepository = featureCodesEnRepository;
    }

    @Transactional
    public void importFeatureCodesEn() {
        String filePath = "C:\\idg\\Intermediary\\datos\\divisiones\\06featureCodes_en.txt";
        log.info("Iniciando importación de feature codes desde: {}", filePath);

        final int JPA_BATCH_SIZE = 1000; // Debe coincidir con hibernate.jdbc.batch_size
        long startTime = System.currentTimeMillis();

        try {
            int totalImported = processFile(filePath, JPA_BATCH_SIZE);

            long totalTime = (System.currentTimeMillis() - startTime) / 1000;
            log.info("Importación completada. Total feature codes importados: {} en {} segundos ({} registros/segundo)",
                    totalImported,
                    totalTime,
                    totalTime > 0 ? totalImported / totalTime : "N/A");
        } catch (Exception e) {
            log.error("Error en importación de feature codes", e);
            throw new RuntimeException("Error en importación de feature codes", e);
        }
    }

    private int processFile(String filePath, int batchSize) {
        List<FeatureCodesEnEntity> batch = new ArrayList<>(batchSize);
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
                    FeatureCodesEnEntity featureCode = parseFeatureCode(nextLine);
                    if (featureCode != null) {
                        batch.add(featureCode);
                    }

                    if (batch.size() >= batchSize) {
                        saveBatch(batch);
                        totalImported += batch.size();
                        batch.clear();

                        // Log intermedio cada 50 registros
                        if (totalImported % 50 == 0) {
                            log.info("Progreso: {} feature codes importados", totalImported);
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
    protected void saveBatch(List<FeatureCodesEnEntity> batch) {
        try {
            featureCodesEnRepository.saveAll(batch);
            featureCodesEnRepository.flush();
        } catch (Exception e) {
            log.error("Error guardando batch de {} feature codes", batch.size(), e);
            throw e;
        }
    }

    private FeatureCodesEnEntity parseFeatureCode(String[] data) {
        try {
            if (data == null || data.length < 2) {
                throw new IllegalArgumentException("Datos insuficientes para crear FeatureCode");
            }

            FeatureCodesEnEntity featureCode = new FeatureCodesEnEntity();

            // Campos principales
            featureCode.setFeatureCode(truncate(data[0], 10));
            featureCode.setName(truncate(data[1], 255));

            // Descripción (puede ser opcional)
            if (data.length > 2) {
                featureCode.setDescription(data[2]);
            }

            return featureCode;
        } catch (Exception e) {
            log.warn("Error parseando feature code: {}", e.getMessage());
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