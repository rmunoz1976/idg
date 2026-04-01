package com.idgroup.Intermediary.pUserProfile;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class UserProfileDTO {

    private final Long userId;
    private final String username;
    private final String email;
    private final Long languageId;

    private final Long rolId;
    private final String rolCode;

    private final Long contactIdentificationTypeId;
    private final String contactIdentificationTypeCode;
    private final String contactIdentificationTypeDescription;
    private final Long contactPersonTypeId;
    private final String contactPersonTypeCode;
    private final String contactIdentificationNumber;
    private final String contactFirstName;
    private final String contactSecondName;
    private final String contactFirstLastName;
    private final String contactSecondLastName;

    private final Long companyId;

    private final Long companyIdentificationTypeId;
    private final String companyIdentificationTypeCode;
    private final String companyIdentificationTypeDescription;
    private final Long companyPersonTypeId;
    private final String companyPersonTypeCode;
    private final String companyIdentificationNumber;
    private final String companyVerificationDigit;
    private final String companyAcronym;
    private final String companyFullName;

    private final Long contactThirdAdministrativeDivisionId;
    private final String contactAddress;
    private final String contactPhone;
    private final String contactMobile;
    private final Long contactPositionId;
    private final String contactPositionDescription;

}