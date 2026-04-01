package com.idgroup.Intermediary.sTrmSFC.service;

import com.idgroup.Intermediary.sTrmSFC.dto.TrmSFCResponseDto;

public interface TrmSFCService {

    TrmSFCResponseDto getTrmData(String date) throws Exception;
}
