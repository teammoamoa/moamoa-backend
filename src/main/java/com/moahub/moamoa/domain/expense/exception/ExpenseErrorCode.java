package com.moahub.moamoa.domain.expense.exception;

import com.moahub.moamoa.global.error.ErrorCode;
import lombok.Getter;
import lombok.RequiredArgsConstructor;

@Getter
@RequiredArgsConstructor
public enum ExpenseErrorCode implements ErrorCode {

    EXPENSE_NOT_FOUND(404, "지출 기록을 찾을 수 없습니다."),
    EXPENSE_INVALID_SPLIT(400, "분할 금액의 합이 총 금액과 일치하지 않습니다."),
    EXPENSE_NO_PERMISSION(403, "지출 기록을 수정/삭제할 권한이 없습니다.");

    private final int status;
    private final String message;
}
