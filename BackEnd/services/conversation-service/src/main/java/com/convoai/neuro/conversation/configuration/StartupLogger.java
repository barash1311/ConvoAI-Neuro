package com.convoai.neuro.conversation.configuration;

import java.util.Arrays;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

@Component
public class StartupLogger implements ApplicationRunner {

    private static final Logger LOGGER = LoggerFactory.getLogger(StartupLogger.class);

    private final ServiceProperties properties;
    private final Environment environment;

    public StartupLogger(ServiceProperties properties, Environment environment) {
        this.properties = properties;
        this.environment = environment;
    }

    @Override
    public void run(ApplicationArguments args) {
        var profiles = environment.getActiveProfiles();
        LOGGER.info("Service ready: name={}, port={}, profiles={}", properties.serviceName(),
                environment.getProperty("server.port", "unknown"),
                profiles.length == 0 ? "default" : Arrays.toString(profiles));
    }
}
