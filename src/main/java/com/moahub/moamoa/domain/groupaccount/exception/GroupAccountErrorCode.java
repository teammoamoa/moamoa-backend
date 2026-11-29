package com.moahub.moamoa.domain.groupaccount.exception;

import com.moahub.moamoa.global.error.ErrorCode;
import lombok.Getter;
import lombok.RequiredArgsConstructor;

@Getter
@RequiredArgsConstructor
public enum GroupAccountErrorCode implements ErrorCode {

    GROUP_NOT_FOUND(404, "모임통장을 찾을 수 없습니다."),
    GROUP_NOT_HOST(403, "방장만 수행할 수 있습니다.");

    private final int status;
    private final String message;
}
