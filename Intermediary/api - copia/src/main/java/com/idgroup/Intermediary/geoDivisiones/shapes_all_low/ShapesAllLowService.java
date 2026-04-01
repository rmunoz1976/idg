package com.idgroup.Intermediary.geoDivisiones.shapes_all_low;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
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
public class ShapesAllLowService {

    private final ShapesAllLowRepository shapesAllLowRepository;

    public ShapesAllLowService(EntityManager entityManager, ShapesAllLowRepository shapesAllLowRepository) {
        this.shapesAllLowRepository = shapesAllLowRepository;
    }

    @Transactional
    public void importShapesAllLow() {
        String filePath = "C:\\idg\\Intermediary\\datos\\divisiones\\07shapes_all_low.txt";
        log.info("Iniciando importación de shapes desde: {}", filePath);

        final int JPA_BATCH_SIZE = 1000; // Debe coincidir con hibernate.jdbc.batch_size
        long startTime = System.currentTimeMillis();

        try {
            int totalImported = processFile(filePath, JPA_BATCH_SIZE);

            long totalTime = (System.currentTimeMillis() - startTime) / 1000;
            log.info("Importación completada. Total shapes importados: {} en {} segundos ({} registros/segundo)",
                    totalImported,
                    totalTime,
                    totalTime > 0 ? totalImported / totalTime : "N/A");
        } catch (Exception e) {
            log.error("Error en importación de shapes", e);
            throw new RuntimeException("Error en importación de shapes", e);
        }
    }

    private int processFile(String filePath, int batchSize) {
        List<ShapesAllLowEntity> batch = new ArrayList<>(batchSize);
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
                    ShapesAllLowEntity shape = parseShape(nextLine);
                    if (shape != null) {
                        batch.add(shape);
                    }

                    if (batch.size() >= batchSize) {
                        saveBatch(batch);
                        totalImported += batch.size();
                        batch.clear();

                        // Log intermedio cada 50 registros
                        if (totalImported % 50 == 0) {
                            log.info("Progreso: {} shapes importados", totalImported);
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
    protected void saveBatch(List<ShapesAllLowEntity> batch) {
        try {
            shapesAllLowRepository.saveAll(batch);
            shapesAllLowRepository.flush();
        } catch (Exception e) {
            log.error("Error guardando batch de {} shapes", batch.size(), e);
            throw e;
        }
    }

    private ShapesAllLowEntity parseShape(String[] data) {
        try {
            if (data == null || data.length < 2 || data[0] == null || data[1] == null) {
                log.warn("Datos insuficientes o nulos. Se esperaban 2 campos (geoNameId y geoJSON)");
                return null;
            }

            ShapesAllLowEntity shape = new ShapesAllLowEntity();

            // Parsear geoNameId
            shape.setGeonameId(Long.parseLong(data[0]));

            // Parsear el JSON para extraer type y coordinates
            ObjectMapper objectMapper = new ObjectMapper();
            JsonNode jsonNode = objectMapper.readTree(data[1]);

            // Extraer shape_type
            String type = jsonNode.get("type").asText();
            if (!type.equals("Polygon") && !type.equals("MultiPolygon")) {
                log.warn("Tipo de shape no válido: {}", type);
                return null;
            }
            shape.setShapeType(ShapesAllLowEntity.ShapeType.valueOf(type));

            // Extraer coordinates (todo el JSON)
            shape.setCoordinates(data[1]);

            return shape;
        } catch (Exception e) {
            log.warn("Error parseando shape: {}", e.getMessage());
            return null;
        }
    }
}