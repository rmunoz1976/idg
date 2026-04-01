package com.idgroup.Intermediary.zEnums;

import lombok.Getter;

@Getter
public enum MsgType {

    ERR(
            "crud.save.error",
            "crud.save.action",
            "crud.update.error",
            "crud.update.action",
            "crud.delete.error",
            "crud.delete.action",
            "json",
            "other",
            "import",
            "register"
    );

    private final String saveError;

    private final String saveAction;

    private final String updateError;

    private final String updateAction;

    private final String deleteError;

    private final String deleteAction;

    private final String json;

    private final String other;

    private final String upload;

    private final String register;

    MsgType(
            String saveError, String saveAction,
            String updateError, String updateAction,
            String deleteError, String deleteAction,
            String json, String other, String upload,
            String register
    ) {

        this.saveError = saveError;
        this.saveAction = saveAction;
        this.updateError = updateError;
        this.updateAction = updateAction;
        this.deleteError = deleteError;
        this.deleteAction = deleteAction;
        this.json = json;
        this.other = other;
        this.upload = upload;
        this.register = register;
    }
}