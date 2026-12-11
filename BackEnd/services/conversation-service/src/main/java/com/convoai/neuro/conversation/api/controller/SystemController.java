package com.convoai.neuro.conversation.api.controller;

import com.convoai.neuro.common.contract.ServiceInfoResponse;
import com.convoai.neuro.conversation.configuration.ServiceProperties;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import static com.convoai.neuro.common.constants.ApiConstants.INTERNAL_SYSTEM_INFO;

@RestController
public class SystemController {

    private final ServiceProperties properties;

    public SystemController(ServiceProperties properties) {
        this.properties = properties;
    }

    @GetMapping(INTERNAL_SYSTEM_INFO)
    public ServiceInfoResponse serviceInfo() {
        return new ServiceInfoResponse(properties.serviceName(), properties.version(), properties.phase());
    }
}
