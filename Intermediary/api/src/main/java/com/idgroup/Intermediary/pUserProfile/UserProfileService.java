package com.idgroup.Intermediary.pUserProfile;

import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class UserProfileService {

    private final UserProfileRepository userProfileRepository;

    public UserProfileService(UserProfileRepository userProfileRepository) {
        this.userProfileRepository = userProfileRepository;
    }

    public List<UserProfileDTO> findUserProfileById(Long userId) {
        if (userId <= 0) {
            throw new IllegalArgumentException("User ID must be positive");
        }

        List<Object[]> queryResults = userProfileRepository.findUserProfileById(userId);

        return queryResults.stream()
                .map(this::mapToUserProfileDto)
                .collect(Collectors.toList());
    }

    public UserProfileDTO mapToUserProfileDto(Object[] row) {
        return UserProfileDTO.builder()
                .userId(getLongValue(row[0]))
                .username(getStringValue(row[1]))
                .email(getStringValue(row[2]))
                .languageId(getLongValue(row[3]))
                .rolId(getLongValue(row[4]))
                .rolCode(getStringValue(row[5]))
                .contactIdentificationTypeId(getLongValue(row[6]))
                .contactIdentificationTypeCode(getStringValue(row[7]))
                .contactIdentificationTypeDescription(getStringValue(row[8]))
                .contactPersonTypeId(getLongValue(row[9]))
                .contactPersonTypeCode(getStringValue(row[10]))
                .contactIdentificationNumber(getStringValue(row[11]))
                .contactFirstName(getStringValue(row[12]))
                .contactSecondName(getStringValue(row[13]))
                .contactFirstLastName(getStringValue(row[14]))
                .contactSecondLastName(getStringValue(row[15]))
                .companyId(getLongValue(row[16]))
                .companyIdentificationTypeId(getLongValue(row[17]))
                .companyIdentificationTypeCode(getStringValue(row[18]))
                .companyIdentificationTypeDescription(getStringValue(row[19]))
                .companyPersonTypeId(getLongValue(row[20]))
                .companyPersonTypeCode(getStringValue(row[21]))
                .companyIdentificationNumber(getStringValue(row[22]))
                .companyVerificationDigit(getStringValue(row[23]))
                .companyAcronym(getStringValue(row[24]))
                .companyFullName(getStringValue(row[25]))
                .contactThirdAdministrativeDivisionId(getLongValue(row[26]))
                .contactAddress(getStringValue(row[27]))
                .contactPhone(getStringValue(row[28]))
                .contactMobile(getStringValue(row[29]))
                .contactPositionId(getLongValue(row[30]))
                .contactPositionDescription(getStringValue(row[31]))
                .build();
    }

    private Long getLongValue(Object value) {
        return (value instanceof Number) ? ((Number) value).longValue() : null;
    }

    private String getStringValue(Object value) {
        if (value == null) {
            return null;
        }
        return value.toString();
    }
}