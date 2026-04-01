package com.idgroup.Intermediary.geoDivisiones.hierarchyNew;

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
public class HierarchyNewService {

    private final HierarchyNewRepository hierarchyRepository;

    public HierarchyNewService(EntityManager entityManager, HierarchyNewRepository hierarchyRepository) {
        this.hierarchyRepository = hierarchyRepository;
    }

    @Transactional
    public void importHierarchy() {
        String filePath = "C:\\idg\\Intermediary\\datos\\divisiones\\04hierarchy.txt";
        log.info("Iniciando importación de jerarquías desde: {}", filePath);

        final int JPA_BATCH_SIZE = 1000; // Debe coincidir con hibernate.jdbc.batch_size
        long startTime = System.currentTimeMillis();

        try {
            int totalImported = processFile(filePath, JPA_BATCH_SIZE);

            long totalTime = (System.currentTimeMillis() - startTime) / 1000;
            log.info("Importación completada. Total jerarquías importadas: {} en {} segundos ({} registros/segundo)",
                    totalImported,
                    totalTime,
                    totalTime > 0 ? totalImported / totalTime : "N/A");
        } catch (Exception e) {
            log.error("Error en importación de jerarquías", e);
            throw new RuntimeException("Error en importación de jerarquías", e);
        }
    }

    private int processFile(String filePath, int batchSize) {
        List<HierarchyNewEntity> batch = new ArrayList<>(batchSize);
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
                if (isFirstLine && (nextLine[0].equals("parentId") || nextLine[0].equals("#parentId"))) {
                    isFirstLine = false;
                    continue;
                }

                try {
                    HierarchyNewEntity hierarchy = parseHierarchy(nextLine);
                    if (hierarchy != null) {
                        batch.add(hierarchy);
                    }

                    if (batch.size() >= batchSize) {
                        saveBatch(batch);
                        totalImported += batch.size();
                        batch.clear();

                        // Log intermedio cada 50 registros
                        if (totalImported % 50 == 0) {
                            log.info("Progreso: {} jerarquías importadas", totalImported);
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
    protected void saveBatch(List<HierarchyNewEntity> batch) {
        try {
            hierarchyRepository.saveAll(batch);
            hierarchyRepository.flush();
        } catch (Exception e) {
            log.error("Error guardando batch de {} jerarquías", batch.size(), e);
            throw e;
        }
    }

    private HierarchyNewEntity parseHierarchy(String[] data) {
        try {
            if (data == null || data.length < 3) {
                throw new IllegalArgumentException("Datos insuficientes para crear Hierarchy");
            }

            HierarchyNewEntity hierarchy = new HierarchyNewEntity();

            // Campos principales
            hierarchy.setParentId(safeParseLong(data[0]));
            hierarchy.setChildId(safeParseLong(data[1]));
            hierarchy.setRelationType(truncate(data[2], 10));

            return hierarchy;
        } catch (Exception e) {
            log.warn("Error parseando jerarquía: {}", e.getMessage());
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