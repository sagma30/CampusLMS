package com.campuslms.storage;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.client.RestClient;

/**
 * Configuration for the active FileStorageService bean.
 * Ensures exactly one FileStorageService implementation is active at runtime:
 * - Local filesystem storage (default for development and automated tests)
 * - Supabase persistent storage (explicitly selected for production)
 */
@Configuration
public class StorageConfig {

    private static final Logger log = LoggerFactory.getLogger(StorageConfig.class);

    @Bean
    @ConditionalOnProperty(name = "app.storage.provider", havingValue = "supabase")
    public FileStorageService supabaseStorageService(
            @Value("${app.storage.supabase.url:}") String supabaseUrl,
            @Value("${app.storage.supabase.service-role-key:}") String serviceRoleKey,
            @Value("${app.storage.supabase.bucket:campuslms-private}") String bucketName,
            @Value("${app.storage.base-path:./storage/campuslms}") String legacyBasePath,
            ObjectProvider<RestClient.Builder> restClientBuilderProvider
    ) {
        if (supabaseUrl == null || supabaseUrl.trim().isEmpty()) {
            throw new IllegalStateException("app.storage.supabase.url (or SUPABASE_URL) must be configured when app.storage.provider=supabase");
        }
        if (serviceRoleKey == null || serviceRoleKey.trim().isEmpty()) {
            throw new IllegalStateException("app.storage.supabase.service-role-key (or SUPABASE_SERVICE_ROLE_KEY) must be configured when app.storage.provider=supabase");
        }

        log.info("Configuring Supabase Storage provider with bucket '{}' at '{}'", bucketName, supabaseUrl);
        LocalStorageService legacyFallback = new LocalStorageService(legacyBasePath);
        RestClient.Builder builder = restClientBuilderProvider.getIfAvailable(RestClient::builder);
        return new SupabaseStorageService(
                supabaseUrl,
                serviceRoleKey,
                bucketName,
                legacyFallback,
                builder
        );
    }

    @Bean
    @ConditionalOnProperty(name = "app.storage.provider", havingValue = "local", matchIfMissing = true)
    public FileStorageService localStorageService(
            @Value("${app.storage.base-path:./storage/campuslms}") String basePath
    ) {
        log.info("Configuring Local Filesystem Storage provider with root directory '{}'", basePath);
        return new LocalStorageService(basePath);
    }
}
