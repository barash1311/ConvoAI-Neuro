package com.convoai.neuro.conversation.configuration;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;

import static com.convoai.neuro.common.constants.ApiConstants.ACTUATOR_HEALTH;
import static com.convoai.neuro.common.constants.ApiConstants.ACTUATOR_INFO;
import static com.convoai.neuro.common.constants.ApiConstants.INTERNAL_SYSTEM_INFO;

@Configuration(proxyBeanMethods = false)
public class SecurityConfiguration {

    @Bean
    SecurityFilterChain securityFilterChain(HttpSecurity http, ServiceProperties properties) throws Exception {
        http
                .httpBasic(AbstractHttpConfigurer::disable)
                .formLogin(AbstractHttpConfigurer::disable)
                .logout(AbstractHttpConfigurer::disable)
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(authorize -> {
                    if (properties.security().publicEndpointsEnabled()) {
                        authorize.requestMatchers(INTERNAL_SYSTEM_INFO, ACTUATOR_HEALTH, ACTUATOR_INFO).permitAll();
                    }
                    authorize.anyRequest().denyAll();
                });
        return http.build();
    }
}
