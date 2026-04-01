package com.idgroup.Intermediary.zSeguridadJwt.mPayLoad.pResponse;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class ProfileRequest {

    private Long userId;

    private String username;

    private String password;

    private String email;

    private Long rolId;

    private Long contactIdentificationTypeId;

    private String contactIdentificationNumber;

    private String contactFirstName;

    private String contactSecondName;

    private String contactFirstLastName;

    private String contactSecondLastName;

    private Long companyPersonTypeId;

    private Long companyIdentificationTypeId;

    private String companyIdentificationNumber;

    private String companyVerificationDigit;

    private String companyAcronym;

    private String companyFullName;

    private Long contactThirdAdministrativeDivisionId;

    private String contactAddress;

    private String contactPhone;

    private String contactMobile;

    private Long contactPositionId;

    private String contactPositionDescription;
}
