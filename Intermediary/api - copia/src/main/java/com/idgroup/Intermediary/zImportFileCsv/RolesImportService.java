package com.idgroup.Intermediary.zImportFileCsv;

import com.idgroup.Intermediary.pRegister.eRegisterRepository.RegisterJwtRepository;
import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zEnums.MsgType;
import com.idgroup.Intermediary.zSeguridadJwt.aSeguridadEntities.RoleEntity;
import com.idgroup.Intermediary.zSeguridadJwt.eSeguridadRepositories.RoleRepository;
import com.idgroup.Intermediary.zValidation.DateUtils;
import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.GeneralValidationUtils;
import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.Objects;

import static com.idgroup.Intermediary.zConstants.Constants.K_4859;

@Service
public class RolesImportService {

    private static final int EXPECTED_ROLE_COUNT = 5;
    private static final int EXPECTED_FIELDS = 2;
    private static final String FILE_NAME = "importar_t003c_roles.txt";
    private final GeneralValidationUtils validationUtils;
    @Value("${path.import}")
    private String importPath;
    @Autowired
    private GeneralValidation generalValidation;
    @Autowired
    private RoleRepository roleRepository;
    @Autowired
    private RegisterJwtRepository registerJwtRepository;

    @Autowired
    public RolesImportService(GeneralValidationUtils validationUtils) {
        this.validationUtils = validationUtils;
    }

    @Transactional
    public ResponseEntity<?> importRoles() throws Exception {

        if (shouldProcessRoles()) {
            String filePath = buildFilePath();
            File importFile = new File(filePath);
            if (!isFileValid(importFile)) {
                return handleInvalidFile();
            }
            validateFileStructure(filePath);
            return processRolesFile(filePath);
        }
        return buildSuccessResponse();
    }

    private boolean shouldProcessRoles() {

        return registerJwtRepository.countEssentialRoles() != EXPECTED_ROLE_COUNT;
    }

    private String buildFilePath() {

        return importPath + "/" + FILE_NAME;
    }

    private boolean isFileValid(File file) {

        return file.exists() && file.isFile();
    }

    private ResponseEntity<?> handleInvalidFile() throws Exception {

        Log.debug(K_4859, this);
        throw new Exception(MsgCode.ERR1480.getCode());
    }

    private void validateFileStructure(String filePath) throws IOException {

        try (BufferedReader reader = new BufferedReader(new FileReader(filePath))) {
            long recordNumber = 0;
            String line;
            while ((line = reader.readLine()) != null) {
                recordNumber++;
                String[] fields = line.split(",");
                if (fields.length != EXPECTED_FIELDS) {
                    throw new IllegalArgumentException("Número inesperado de campos " + fields.length +
                            ", para roles en el registro número: " + recordNumber);
                }
            }
        }
    }

    private ResponseEntity<?> processRolesFile(String filePath) {

        Log.debug(K_4859, this);
        LocalDateTime creationDate = LocalDateTime.parse(Objects.requireNonNull(
                DateUtils.getCurrentDateTimeByType(2)));
        try (BufferedReader reader = new BufferedReader(new FileReader(filePath))) {
            long recordNumber = 0;
            String line;
            while ((line = reader.readLine()) != null) {
                recordNumber++;
                String[] fields = line.split(",");
                if (fields.length == EXPECTED_FIELDS) {
                    RoleEntity role = createRoleEntity(fields);
                    roleRepository.save(role);
                } else {
                    return handleInvalidRecord(recordNumber, fields.length);
                }
            }
        } catch (Exception e) {
            Log.debug(K_4859, this, e);
            throw new RuntimeException(e);
        }
        return buildSuccessResponse();
    }

    private RoleEntity createRoleEntity(String[] fields) {
        RoleEntity role = new RoleEntity();
        role.setId(Long.valueOf(fields[0].trim()));
        role.setName(fields[1].trim()); // Guardar directamente como String
        return role;
    }

    private ResponseEntity<?> handleInvalidRecord(long recordNumber, int fieldsCount) throws Exception {

        Log.debug(K_4859, this);
        throw new Exception(MsgCode.ERR1440.getCode());
    }

    private ResponseEntity<?> buildSuccessResponse() {
        GeneralValidation generalValidation = GeneralValidation.builder()
                .message(MsgType.ERR.getUpload())
                .detail(MsgType.ERR.getUpload())
                .build();
        return generalValidation.buildResponse(validationUtils, true, MsgType.ERR.getUpload(), MsgCode.ERR1470.getCode());
    }
}