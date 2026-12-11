package com.convoai.neuro.conversation.configuration;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "app")
public record ServiceProperties(
        @NotBlank String serviceName,
        @NotBlank String version,
        @NotBlank String phase,
        @NotNull @Valid Security security) {

    public record Security(boolean publicEndpointsEnabled) {
    }
}
