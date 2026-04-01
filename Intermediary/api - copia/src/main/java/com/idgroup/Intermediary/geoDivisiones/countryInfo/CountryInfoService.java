package com.idgroup.Intermediary.geoDivisiones.countryInfo;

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
import java.util.ArrayList;
import java.util.List;

@SuppressWarnings("ALL")
@Service
@Slf4j
public class CountryInfoService {

    private final EntityManager entityManager;
    private final CountryInfoRepository countryInfoRepository;

    public CountryInfoService(EntityManager entityManager, CountryInfoRepository countryInfoRepository) {
        this.entityManager = entityManager;
        this.countryInfoRepository = countryInfoRepository;
    }

    @Transactional
    public void importCountryInfo() {
        String filePath = "C:\\idg\\Intermediary\\datos\\divisiones\\01countryInfo.txt";
        log.info("Iniciando importación de países desde: {}", filePath);

        final int JPA_BATCH_SIZE = 1000; // Debe coincidir con hibernate.jdbc.batch_size
        long startTime = System.currentTimeMillis();

        try {
            int totalImported = processFile(filePath, JPA_BATCH_SIZE);

            long totalTime = (System.currentTimeMillis() - startTime) / 1000;
            log.info("Importación completada. Total países importados: {} en {} segundos ({} países/segundo)",
                    totalImported,
                    totalTime,
                    totalTime > 0 ? totalImported / totalTime : "N/A");
        } catch (Exception e) {
            log.error("Error en importación de países", e);
            throw new RuntimeException("Error en importación de países", e);
        }
    }

    private int processFile(String filePath, int batchSize) {
        List<CountryInfoEntity> batch = new ArrayList<>(batchSize);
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
                if (isFirstLine && (nextLine[0].equals("ISO") || nextLine[0].equals("#ISO"))) {
                    isFirstLine = false;
                    continue;
                }

                try {
                    CountryInfoEntity country = parseCountryInfo(nextLine);
                    if (country != null) {
                        batch.add(country);
                    }

                    if (batch.size() >= batchSize) {
                        saveBatch(batch);
                        totalImported += batch.size();
                        batch.clear();

                        // Log intermedio cada 50 registros
                        if (totalImported % 50 == 0) {
                            log.info("Progreso: {} países importados", totalImported);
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
    protected void saveBatch(List<CountryInfoEntity> batch) {
        try {
            countryInfoRepository.saveAll(batch);
            countryInfoRepository.flush();
        } catch (Exception e) {
            log.error("Error guardando batch de {} países", batch.size(), e);
            throw e;
        }
    }

    private CountryInfoEntity parseCountryInfo(String[] data) {
        try {
            if (data == null || data.length < 19) {
                throw new IllegalArgumentException("Datos insuficientes para crear CountryInfo");
            }

            CountryInfoEntity country = new CountryInfoEntity();

            // Campos principales
            country.setIso(truncate(data[0], 2));
            country.setIso3(truncate(data[1], 3));
            country.setIsoNumeric(truncate(data[2], 3));
            country.setFips(truncate(data[3], 2));
            country.setCountry(truncate(data[4], 100));
            country.setCapital(truncate(data[5], 100));

            // Campos numéricos
            if (!data[6].isEmpty()) country.setAreaInSqKm(new BigDecimal(data[6]));
            //if (!data[7].isEmpty()) country.setPopulation((long) Math.toIntExact(safeParseLong(data[7])));
            if (data[7] != null && !data[7].isEmpty()) {
                country.setPopulation(safeParseLong(data[7]));
            }

            // Otros campos
            country.setContinent(truncate(data[8], 2));
            country.setTld(truncate(data[9], 10));
            country.setCurrencyCode(truncate(data[10], 3));
            country.setCurrencyName(truncate(data[11], 50));
            country.setPhone(truncate(data[12], 20));
            country.setPostalCodeFormat(truncate(data[13], 50));
            country.setPostalCodeRegex(truncate(data[14], 100));
            country.setLanguages(truncate(data[15], 255));

            // Geoname ID
//            if (!data[16].isEmpty()) country.setGeonameId(Math.toIntExact(safeParseLong(data[16])));
            if (data[16] != null && !data[16].isEmpty()) {
                country.setGeonameId(safeParseLong(data[16]));
            }

            // Vecinos y código FIPS equivalente
            country.setNeighbours(truncate(data[17], 100));
            if (data.length > 18) country.setEquivalentFipsCode(truncate(data[18], 10));

            return country;
        } catch (Exception e) {
            log.warn("Error parseando país: {}", e.getMessage());
            return null;
        }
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

    private String truncate(String value, int maxLength) {
        if (value == null) {
            return null;
        }
        return value.length() > maxLength ? value.substring(0, maxLength) : value;
    }
}