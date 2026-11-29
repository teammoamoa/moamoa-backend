package com.moahub.moamoa.global.common;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.moahub.moamoa.global.error.ErrorCode;
import java.util.List;
import lombok.Getter;

@Getter
@JsonInclude(JsonInclude.Include.NON_NULL)
public class ApiResponse<T> {

    private final String status;
    private final int httpStatus;
    private final String code;
    private final String message;
    private final T data;
    private final List<FieldError> fieldErrors;

    private ApiResponse(String status, int httpStatus, String code, String message, T data,
            List<FieldError> fieldErrors) {
        this.status = status;
        this.httpStatus = httpStatus;
        this.code = code;
        this.message = message;
        this.data = data;
        this.fieldErrors = fieldErrors;
    }

    // ── 성공 응답 ──

    public static <T> ApiResponse<T> success(T data) {
        return new ApiResponse<>("success", 200, "SUCCESS", null, data, null);
    }

    public static ApiResponse<Void> success() {
        return new ApiResponse<>("success", 200, "SUCCESS", null, null, null);
    }

    public static <T> ApiResponse<T> created(T data) {
        return new ApiResponse<>("success", 201, "CREATED", null, data, null);
    }

    // ── 에러 응답 ──

    public static ApiResponse<Void> error(ErrorCode errorCode) {
        return new ApiResponse<>("error", errorCode.getStatus(), errorCode.name(),
                errorCode.getMessage(), null, null);
    }

    public static ApiResponse<Void> error(ErrorCode errorCode, String message) {
        return new ApiResponse<>("error", errorCode.getStatus(), errorCode.name(),
                message, null, null);
    }

    public static ApiResponse<Void> error(ErrorCode errorCode, List<FieldError> fieldErrors) {
        return new ApiResponse<>("error", errorCode.getStatus(), errorCode.name(),
                errorCode.getMessage(), null, fieldErrors);
    }

    // ── FieldError ──

    public record FieldError(
            String field,
            String message
    ) {
    }
}
