package com.idgroup.Intermediary.geoDivisiones.allcountries;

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
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.sql.Date;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.List;

@Service
@Slf4j
public class AllCountriesService {

    private final EntityManager entityManager;
    private final AllCountriesRepository allCountriesRepository;

    public AllCountriesService(EntityManager entityManager, AllCountriesRepository allCountriesRepository) {
        this.entityManager = entityManager;
        this.allCountriesRepository = allCountriesRepository;
    }

    @Transactional
    public void importAllCountriesInBatches() {
        String filePath = "C:\\idg\\Intermediary\\datos\\divisiones\\all\\09allCountries09.txt"; // Ajusta la ruta según sea necesario
        log.info("Iniciando importación masiva desde: {}", filePath);

        // Configuración de procesamiento por lotes
        final int BATCH_SIZE = 1000;
        final int RECORDS_PER_LOT = 100000;
        final int LOG_INTERVAL = 50000;

        long totalProcessed = 0;
        long startTime = System.currentTimeMillis();

        try {
            int lotNumber = 0;
            while (true) {
                int startRecord = lotNumber * RECORDS_PER_LOT;

                logLotStart(lotNumber + 1, startRecord, totalProcessed);

                int recordsProcessed = processLot(filePath, startRecord, RECORDS_PER_LOT, BATCH_SIZE, LOG_INTERVAL);
                totalProcessed += recordsProcessed;

                // Limpiar recursos entre lotes
                clearPersistenceContext();
                logMemoryUsage();

                if (recordsProcessed < RECORDS_PER_LOT) {
                    break; // Fin del archivo
                }

                lotNumber++;
            }

            logCompletion(totalProcessed, startTime);
            log.info("*** FIN: {}", filePath);
        } catch (Exception e) {
            log.error("Error en importación masiva", e);
            throw new RuntimeException("Error en importación masiva", e);
        }
    }

    private void logLotStart(int lotNumber, int startRecord, long totalProcessed) {
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        String currentDateTime = sdf.format(new java.util.Date());
        log.info("Procesando lote {}: desde registro {} - Hora: {}",
                lotNumber, startRecord, currentDateTime);
    }

    private int processLot22(String filePath, int startRecord, int recordsToProcess, int batchSize, int logInterval) {
        List<AllCountriesEntity> batch = new ArrayList<>(batchSize);
        int totalImported = 0;
        int lineNumber = 0;
        long lotStartTime = System.currentTimeMillis();

        CSVParser parser = new CSVParserBuilder()
                .withSeparator('\t')
                .withIgnoreLeadingWhiteSpace(true)
                .build();

        try (CSVReader reader = new CSVReaderBuilder(
                new InputStreamReader(new FileInputStream(filePath), StandardCharsets.UTF_8))
                .withCSVParser(parser)
                .build()) {

            String[] nextLine;
            while ((nextLine = reader.readNext()) != null && totalImported < recordsToProcess) {
                lineNumber++;

                if (lineNumber <= startRecord) {
                    continue;
                }

                try {
                    AllCountriesEntity record = parseRecordSafely(nextLine);
                    if (record != null) {
                        batch.add(record);
                    }

                    if (batch.size() >= batchSize) {
                        saveBatch(batch);
                        totalImported += batch.size();
                        batch.clear();

                        if (totalImported % logInterval == 0) {
                            log.info("Procesados {} registros (Línea actual: {})", totalImported, lineNumber);
                        }
                    }
                } catch (Exception e) {
                    // Registra el número de línea exacto donde falla
                    log.error("ERROR CRÍTICO en línea {}: {}", lineNumber, e.getMessage());
                    log.error("Contenido de la línea problemática: {}", String.join("|", nextLine));
                    throw e; // Relanza la excepción para detener el proceso
                }
            }

            if (!batch.isEmpty()) {
                saveBatch(batch);
                totalImported += batch.size();
            }

            logLotCompletion(totalImported, lotStartTime);
        } catch (IOException | CsvValidationException e) {
            log.error("Error al procesar lote después de la línea {}", lineNumber, e);
        }

        return totalImported;
    }

    private int processLot(String filePath, int startRecord, int recordsToProcess, int batchSize, int logInterval) {
        List<AllCountriesEntity> batch = new ArrayList<>(batchSize);
        int totalImported = 0;
        int lineNumber = 0;
        long lotStartTime = System.currentTimeMillis();

        CSVParser parser = new CSVParserBuilder()
                .withSeparator('\t')
                .withIgnoreLeadingWhiteSpace(true)
                .build();

        try (CSVReader reader = new CSVReaderBuilder(
                new InputStreamReader(new FileInputStream(filePath), StandardCharsets.UTF_8))
                .withCSVParser(parser)
                .build()) {

            String[] nextLine;
            while ((nextLine = reader.readNext()) != null && totalImported < recordsToProcess) {
                lineNumber++;

                if (lineNumber <= startRecord) {
                    continue;
                }

                try {
                    AllCountriesEntity record = parseRecordSafely(nextLine);
                    if (record != null) {
                        batch.add(record);
                    }

                    if (batch.size() >= batchSize) {
                        saveBatch(batch);
                        totalImported += batch.size();
                        batch.clear();

                        // Log intermedio
                        if (totalImported % logInterval == 0) {
                            logProgress(totalImported, lotStartTime);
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

            logLotCompletion(totalImported, lotStartTime);
        } catch (IOException | CsvValidationException e) {
            log.error("Error al procesar lote", e);
        }

        return totalImported;
    }

    private AllCountriesEntity parseRecordSafely(String[] data) {
        try {
            if (data == null || data.length < 19) {
                throw new IllegalArgumentException("Datos insuficientes para crear registro");
            }

            AllCountriesEntity record = new AllCountriesEntity();

            // Campos obligatorios
            record.setGeonameId(safeParseInt(data[0]));
            record.setName(truncate(data[1], 200));
            record.setAsciiname(truncate(data[2], 200));
            record.setAlternatenames(data[3]);

            // Coordenadas
            if (!data[4].isEmpty()) record.setLatitude(new BigDecimal(data[4]));
            if (!data[5].isEmpty()) record.setLongitude(new BigDecimal(data[5]));

            // Códigos y clasificaciones
            record.setFeatureClass(truncate(data[6], 1));
            record.setFeatureCode(truncate(data[7], 10));
            record.setCountryCode(truncate(data[8], 2));

            // Campos opcionales
            record.setCc2(truncate(data[9], 200));
            record.setAdmin1Code(truncate(data[10], 20));
            record.setAdmin2Code(truncate(data[11], 80));
            record.setAdmin3Code(truncate(data[12], 20));
            record.setAdmin4Code(truncate(data[13], 20));

            // Población y elevación
            if (!data[14].isEmpty()) record.setPopulation(Long.parseLong(data[14]));
            if (!data[15].isEmpty()) record.setElevation(Long.parseLong(data[15]));
            if (!data[16].isEmpty()) record.setDem(Long.parseLong(data[16]));

            // Zona horaria y fecha
            record.setTimezone(truncate(data[17], 40));
            if (!data[18].isEmpty()) {
                record.setModificationDate(Date.valueOf(data[18])); // Formato esperado: yyyy-MM-dd
            }

            return record;
        } catch (Exception e) {
            log.warn("Error parseando registro: {}", e.getMessage());
            return null;
        }
    }

    private void logProgress(int totalImported, long lotStartTime) {
        log.info("  Progreso lote: {} registros ({} segundos)",
                totalImported, (System.currentTimeMillis() - lotStartTime) / 1000);
    }

    private void logLotCompletion(int totalImported, long lotStartTime) {
        long lotTime = (System.currentTimeMillis() - lotStartTime) / 1000;
        log.info("Lote completado. Registros: {} en {} segundos ({} registros/segundo)",
                totalImported,
                lotTime,
                lotTime > 0 ? totalImported / lotTime : "N/A");
    }

    private void logCompletion(long totalProcessed, long startTime) {
        long totalTime = (System.currentTimeMillis() - startTime) / 1000;
        log.info("Importación completada. Total registros: {} en {} segundos ({} registros/segundo)",
                totalProcessed,
                totalTime,
                totalTime > 0 ? totalProcessed / totalTime : "N/A");
    }

    private void clearPersistenceContext() {
        try {
            entityManager.clear(); // Limpiar el persistence context
            System.gc(); // Sugerir garbage collection
            Thread.sleep(500); // Pequeña pausa para GC
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            log.warn("Interrupción durante limpieza de memoria");
        }
    }

    private void logMemoryUsage() {
        Runtime runtime = Runtime.getRuntime();
        long usedMemory = (runtime.totalMemory() - runtime.freeMemory()) / (1024 * 1024);
        long maxMemory = runtime.maxMemory() / (1024 * 1024);
        log.debug("Uso de memoria: {} MB / {} MB", usedMemory, maxMemory);
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    protected void saveBatch(List<AllCountriesEntity> batch) {
        try {
            allCountriesRepository.saveAll(batch);
            allCountriesRepository.flush();
        } catch (Exception e) {
            log.error("Error guardando batch de {} registros", batch.size(), e);
            throw e;
        }
    }

    private Long safeParseInt(String value) {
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

    private String truncate(String value, int maxLength) {
        if (value == null) {
            return null;
        }
        return value.length() > maxLength ? value.substring(0, maxLength) : value;
    }
}