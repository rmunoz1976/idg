package com.idgroup.Intermediary.zValidation;

import com.idgroup.Intermediary.zEnums.MsgCode;
import com.idgroup.Intermediary.zEnums.MsgType;
import lombok.*;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Component;

import static com.idgroup.Intermediary.zConstants.Constants.K_8147;

@Getter
@Setter
@Builder
@AllArgsConstructor
@NoArgsConstructor
@Component
public class GeneralValidation {
    private boolean success = false;
    private String action;
    private String code;
    private String key;
    private String description;
    private String message;
    private String detail;

    public ResponseEntity<GeneralValidation> buildResponse(GeneralValidationUtils validationUtils, boolean success,
                                                           String action, String code) {

        Log.debug(K_8147, this, code);

        if (!MsgType.ERR.getRegister().equals(action) &&
                !MsgType.ERR.getJson().equals(action)) {
            setStatusDetails(success, action);
        }

        return validationUtils.buildFinalResponse(success, action, this.code,
                description, message, detail);
    }

    private void setStatusDetails(boolean success, String action) {

        if (success) {
            setSuccessDetails(action);
        } else {
            setErrorDetails(action);
        }
    }

    private void setSuccessDetails(String action) {
        MsgCode msgCode = resolveSuccessMsgCode(action);
        if (msgCode != null) {
            setMessageDetails(msgCode);
        }
    }

    private void setErrorDetails(String action) {
        MsgCode msgCode = resolveErrorMsgCode(action);
        if (msgCode != null) {
            setMessageDetails(msgCode);
        }
    }

    private void setMessageDetails(MsgCode msgCode) {
        this.code = msgCode.getCode();
        this.description = msgCode.getDescription();
        this.message = msgCode.getMessage();
        this.detail = msgCode.getDetail();
    }

    private MsgCode resolveSuccessMsgCode(String action) {
        if (MsgType.ERR.getSaveAction().equals(action)) {
            return MsgCode.MSG1001;
        } else if (MsgType.ERR.getUpdateAction().equals(action)) {
            return MsgCode.MSG1003;
        } else if (MsgType.ERR.getDeleteAction().equals(action)) {
            return MsgCode.MSG1005;
        }
        return null;
    }

    private MsgCode resolveErrorMsgCode(String action) {
        if (MsgType.ERR.getSaveError().equals(action)) {
            return MsgCode.MSG1002;
        } else if (MsgType.ERR.getUpdateError().equals(action)) {
            return MsgCode.MSG1004;
        } else if (MsgType.ERR.getDeleteError().equals(action)) {
            return MsgCode.MSG1006;
        }
        return null;
    }
}