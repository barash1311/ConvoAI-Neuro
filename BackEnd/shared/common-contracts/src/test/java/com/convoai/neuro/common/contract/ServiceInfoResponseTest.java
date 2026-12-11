package com.convoai.neuro.common.contract;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import org.junit.jupiter.api.Test;

class ServiceInfoResponseTest {

    @Test
    void preservesImmutableServiceMetadata() {
        var response = new ServiceInfoResponse("api-gateway", "0.1.0-SNAPSHOT", "01");

        assertEquals("api-gateway", response.serviceName());
        assertEquals("0.1.0-SNAPSHOT", response.version());
        assertEquals("01", response.phase());
    }

    @Test
    void rejectsBlankMetadata() {
        assertThrows(IllegalArgumentException.class,
                () -> new ServiceInfoResponse(" ", "0.1.0-SNAPSHOT", "01"));
    }
}
