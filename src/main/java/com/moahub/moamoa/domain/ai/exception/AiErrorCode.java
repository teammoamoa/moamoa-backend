package com.moahub.moamoa.domain.ai.exception;

import com.moahub.moamoa.global.error.ErrorCode;
import lombok.Getter;
import lombok.RequiredArgsConstructor;

@Getter
@RequiredArgsConstructor
public enum AiErrorCode implements ErrorCode {

    AI_SERVICE_UNAVAILABLE(503, "AI 서비스를 일시적으로 사용할 수 없습니다."),
    AI_RATE_LIMITED(429, "AI 요청 한도를 초과했습니다.");

    private final int status;
    private final String message;
}
