package com.moahub.moamoa.domain.auth.exception;

import com.moahub.moamoa.global.error.ErrorCode;
import lombok.Getter;
import lombok.RequiredArgsConstructor;

@Getter
@RequiredArgsConstructor
public enum AuthErrorCode implements ErrorCode {

    AUTH_INVALID_TOKEN(401, "유효하지 않은 토큰입니다."),
    AUTH_EXPIRED_TOKEN(401, "만료된 토큰입니다."),
    AUTH_UNAUTHORIZED(401, "인증이 필요합니다."),
    AUTH_FORBIDDEN(403, "접근 권한이 없습니다."),
    MEMBER_NOT_FOUND(404, "회원을 찾을 수 없습니다.");

    private final int status;
    private final String message;
}