package com.moahub.moamoa.global.error;

public interface ErrorCode {

    String name();

    int getStatus();

    String getMessage();
}