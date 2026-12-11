package com.convoai.neuro.common.contract;

import java.util.Objects;

public record ServiceInfoResponse(String serviceName, String version, String phase) {

    public ServiceInfoResponse {
        serviceName = requireText(serviceName, "serviceName");
        version = requireText(version, "version");
        phase = requireText(phase, "phase");
    }

    private static String requireText(String value, String fieldName) {
        Objects.requireNonNull(value, fieldName + " must not be null");
        if (value.isBlank()) {
            throw new IllegalArgumentException(fieldName + " must not be blank");
        }
        return value;
    }
}
