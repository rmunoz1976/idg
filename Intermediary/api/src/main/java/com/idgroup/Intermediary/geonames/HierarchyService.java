package com.idgroup.Intermediary.geonames;

import com.opencsv.CSVParser;
import com.opencsv.CSVParserBuilder;
import com.opencsv.CSVReader;
import com.opencsv.CSVReaderBuilder;
import com.opencsv.exceptions.CsvValidationException;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

@Service
@Slf4j
public class HierarchyService {

    private final EntityManager entityManager;
    private final HierarchyRepository hierarchyRepository;

    @Value("${path.import}")
    private String importPath;

    @Autowired
    public HierarchyService(EntityManager entityManager,
                            PlacesRepository placesRepository,
                            HierarchyRepository hierarchyRepository) {
        this.entityManager = entityManager;
        this.hierarchyRepository = hierarchyRepository;
    }

    @Transactional
    public void importHierarchies() {
        String filePath = "C:\\idg\\Intermediary\\datos\\carga\\03hierarchy.txt";
        log.info("Iniciando importación de jerarquías desde: {}", filePath);

        // Verificación previa del archivo
        File file = new File(filePath);
        if (!file.exists() || !file.isFile()) {
            log.error("El archivo de jerarquías no existe o no es válido: {}", filePath);
            throw new RuntimeException("Archivo de jerarquías no encontrado: " + filePath);
        }

        final int BATCH_SIZE = 1000;
        List<Hierarchy> batch = new ArrayList<>(BATCH_SIZE);
        int totalImported = 0;
        long startTime = System.currentTimeMillis();

        CSVParser parser = new CSVParserBuilder()
                .withSeparator('\t')
                .withIgnoreLeadingWhiteSpace(true)
                .build();

        try (InputStreamReader reader = new InputStreamReader(
                new FileInputStream(file), StandardCharsets.UTF_8);
             CSVReader csvReader = new CSVReaderBuilder(reader)
                     .withCSVParser(parser)
                     .build()) {

            String[] nextLine;
            while ((nextLine = csvReader.readNext()) != null) {
                try {
                    Hierarchy hierarchy = parseHierarchy(nextLine);
                    if (hierarchy != null) {
                        batch.add(hierarchy);
                    }

                    if (batch.size() >= BATCH_SIZE) {
                        saveHierarchyBatch(batch);
                        totalImported += batch.size();
                        batch.clear();

                        if (totalImported % 50000 == 0) {
                            log.info("Progreso: {} jerarquías importadas", totalImported);
                        }
                    }
                } catch (Exception e) {
                    log.warn("Error procesando línea de jerarquía: {}", e.getMessage());
                }
            }

            // Guardar los últimos registros del batch
            if (!batch.isEmpty()) {
                saveHierarchyBatch(batch);
                totalImported += batch.size();
            }

            long totalTime = (System.currentTimeMillis() - startTime) / 1000;
            log.info("Importación de jerarquías completada. Total: {} en {} segundos ({} registros/segundo)",
                    totalImported,
                    totalTime,
                    totalTime > 0 ? totalImported / totalTime : "N/A");
        } catch (FileNotFoundException e) {
            log.error("Archivo no encontrado: {}", filePath, e);
            throw new RuntimeException("No se pudo encontrar el archivo de jerarquías", e);
        } catch (IOException e) {
            log.error("Error de E/S al leer el archivo: {}", filePath, e);
            throw new RuntimeException("Error de lectura del archivo de jerarquías", e);
        } catch (CsvValidationException e) {
            log.error("Error de validación CSV en el archivo: {}", filePath, e);
            throw new RuntimeException("Formato CSV inválido en el archivo de jerarquías", e);
        } catch (Exception e) {
            log.error("Error inesperado al procesar jerarquías", e);
            throw new RuntimeException("Error inesperado al importar jerarquías", e);
        }
    }

    private Hierarchy parseHierarchy(String[] data) {
        if (data == null || data.length < 3) {
            log.warn("Datos insuficientes para crear jerarquía");
            return null;
        }

        try {
            Hierarchy hierarchy = new Hierarchy();
            hierarchy.setParentId(Long.parseLong(data[0]));
            hierarchy.setChildId(Long.parseLong(data[1]));

            // El tipo de relación es opcional, puede no estar presente
            if (!data[2].isEmpty()) {
                hierarchy.setRelationType(data[2].length() > 10 ?
                        data[2].substring(0, 10) : data[2]);
            }

            return hierarchy;
        } catch (NumberFormatException e) {
            log.warn("Error parseando IDs de jerarquía: {}", e.getMessage());
            return null;
        }
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    protected void saveHierarchyBatch(List<Hierarchy> batch) {
        try {
            hierarchyRepository.saveAll(batch);
            hierarchyRepository.flush();
            entityManager.clear(); // Limpiar el persistence context para liberar memoria
        } catch (Exception e) {
            log.error("Error guardando batch de jerarquías ({} registros)", batch.size(), e);
            throw e;
        }
    }
}