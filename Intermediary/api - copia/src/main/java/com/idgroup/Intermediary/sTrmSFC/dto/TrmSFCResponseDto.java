package com.idgroup.Intermediary.sTrmSFC.dto;

import lombok.Data;

import java.util.Date;

@Data
public class TrmSFCResponseDto {

    private Data data;

    private String web;

    public TrmSFCResponseDto(String web) {

        this.web = web;
    }

    @lombok.Data
    public static class Data {

        private String unit;

        private Date validityFrom;

        private Date validityTo;

        private double value;

        private boolean success;
    }
}