package com.moahub.moamoa.domain.settlement.exception;

import com.moahub.moamoa.global.error.ErrorCode;
import lombok.Getter;
import lombok.RequiredArgsConstructor;

@Getter
@RequiredArgsConstructor
public enum SettlementErrorCode implements ErrorCode {

    SETTLE_NOT_FOUND(404, "정산을 찾을 수 없습니다."),
    SETTLE_ALREADY_PAID(409, "이미 정산 완료된 항목입니다.");

    private final int status;
    private final String message;
}
