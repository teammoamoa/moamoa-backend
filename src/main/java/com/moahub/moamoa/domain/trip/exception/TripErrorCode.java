package com.moahub.moamoa.domain.trip.exception;

import com.moahub.moamoa.global.error.ErrorCode;
import lombok.Getter;
import lombok.RequiredArgsConstructor;

@Getter
@RequiredArgsConstructor
public enum TripErrorCode implements ErrorCode {

    TRIP_NOT_FOUND(404, "여행을 찾을 수 없습니다."),
    TRIP_NOT_HOST(403, "방장만 수행할 수 있습니다."),
    TRIP_ALREADY_JOINED(409, "이미 참여한 여행입니다.");

    private final int status;
    private final String message;
}
