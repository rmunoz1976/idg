package com.idgroup.Intermediary.geonames;

import com.opencsv.CSVParser;
import com.opencsv.CSVParserBuilder;
import com.opencsv.CSVReader;
import com.opencsv.CSVReaderBuilder;
import com.opencsv.exceptions.CsvValidationException;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStreamReader;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

@Service
@Slf4j
public class PlacesService {

    private final EntityManager entityManager;
    private final PlacesRepository placeRepository;

    @Value("${path.import}")
    private String importPath;

    public PlacesService(EntityManager entityManager, PlacesRepository placeRepository) {
        this.entityManager = entityManager;
        this.placeRepository = placeRepository;
    }

    @Transactional
    public void importPlacesInBatches() {
        String filePath = "C:\\idg\\Intermediary\\datos\\carga\\new\\allCountries.txt";
        log.info("Iniciando importación masiva desde: {}", filePath);

        final int JPA_BATCH_SIZE = 1000; // Debe coincidir con hibernate.jdbc.batch_size
        final int RECORDS_PER_LOT = 500000;
        final long TOTAL_RECORDS = 13250762L;

        long totalProcessed = 0;
        long startTime = System.currentTimeMillis();

        try {
            for (int lotNumber = 0; totalProcessed < TOTAL_RECORDS; lotNumber++) {
                int startRecord = lotNumber * RECORDS_PER_LOT;
                int endRecord = Math.min(startRecord + RECORDS_PER_LOT, (int) TOTAL_RECORDS) - 1;

                // Obtener fecha y hora actual
                java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
                String currentDateTime = sdf.format(new java.util.Date());

                log.info("Procesando lote {}: registros {} a {} ({}% - {})",
                        lotNumber + 1,
                        startRecord,
                        endRecord,
                        String.format("%.1f", (totalProcessed * 100.0 / TOTAL_RECORDS)),
                        currentDateTime);

                int recordsProcessed = processLot(filePath, startRecord, RECORDS_PER_LOT, JPA_BATCH_SIZE);
                totalProcessed += recordsProcessed;

                // Limpiar recursos entre lotes
                clearPersistenceContext();
                logMemoryUsage();

                if (recordsProcessed < RECORDS_PER_LOT) {
                    break;
                }
            }

            long totalTime = (System.currentTimeMillis() - startTime) / 1000;
            log.info("Importación completada. Total registros: {} en {} segundos ({} registros/segundo)",
                    totalProcessed,
                    totalTime,
                    totalTime > 0 ? totalProcessed / totalTime : "N/A");
        } catch (Exception e) {
            log.error("Error en importación masiva", e);
            throw new RuntimeException("Error en importación masiva", e);
        }
    }

    private int processLot(String filePath, int startRecord, int recordsToProcess, int batchSize) {
        List<PlacesEntity> batch = new ArrayList<>(batchSize);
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
                    PlacesEntity place = parsePlaceSafely(nextLine);
                    if (place != null) {
                        batch.add(place);
                    }

                    if (batch.size() >= batchSize) {
                        saveBatch(batch);
                        totalImported += batch.size();
                        batch.clear();

                        // Log intermedio cada 50k registros
                        if (totalImported % 50000 == 0) {
                            log.info("  Progreso lote: {} registros ({} segundos)",
                                    totalImported, (System.currentTimeMillis() - lotStartTime) / 1000);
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

            long lotTime = (System.currentTimeMillis() - lotStartTime) / 1000;
            log.info("Lote completado. Registros: {} en {} segundos ({} registros/segundo)",
                    totalImported,
                    lotTime,
                    lotTime > 0 ? totalImported / lotTime : "N/A");
        } catch (IOException | CsvValidationException e) {
            log.error("Error al procesar lote", e);
        }

        return totalImported;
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
    protected void saveBatch(List<PlacesEntity> batch) {
        try {
            placeRepository.saveAll(batch);
            placeRepository.flush();
        } catch (Exception e) {
            log.error("Error guardando batch de {} registros", batch.size(), e);
            throw e;
        }
    }

    private PlacesEntity parsePlaceSafely(String[] data) {
        try {
            if (data == null || data.length < 19) {
                throw new IllegalArgumentException("Datos insuficientes para crear Place");
            }

            PlacesEntity place = new PlacesEntity();
            place.setGeonameid(safeParseInt(data[0]));
            place.setName(truncate(data[1], 200));
            place.setAsciiname(truncate(data[2], 200));

            // Coordenadas
            if (!data[4].isEmpty()) place.setLatitude(new BigDecimal(data[4]));
            if (!data[5].isEmpty()) place.setLongitude(new BigDecimal(data[5]));

            // Códigos y clasificaciones
            place.setFeatureClass(truncate(data[6], 1));
            place.setFeatureCode(truncate(data[7], 10));
            place.setCountryCode(truncate(data[8], 2));

            // Códigos administrativos opcionales
            place.setAdmin1Code(truncate(data[10], 20));
            place.setAdmin2Code(truncate(data[11], 80));
            place.setAdmin3Code(truncate(data[12], 20));
            place.setAdmin4Code(truncate(data[13], 20));

            // Zona horaria
            place.setTimezone(truncate(data[17], 40));

            return place;
        } catch (Exception e) {
            log.warn("Error parseando registro: {}", e.getMessage());
            return null;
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