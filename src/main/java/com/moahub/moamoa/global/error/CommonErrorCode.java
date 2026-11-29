package com.moahub.moamoa.global.error;

import lombok.Getter;
import lombok.RequiredArgsConstructor;

@Getter
@RequiredArgsConstructor
public enum CommonErrorCode implements ErrorCode {

    COMMON_INVALID_INPUT(400, "입력값이 올바르지 않습니다."),
    COMMON_RESOURCE_NOT_FOUND(404, "요청한 리소스를 찾을 수 없습니다."),
    COMMON_INTERNAL_ERROR(500, "서버 내부 오류가 발생했습니다.");

    private final int status;
    private final String message;
}