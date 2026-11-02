package com.campuslms.storage;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.boot.autoconfigure.AutoConfigurations;
import org.springframework.boot.autoconfigure.web.client.RestClientAutoConfiguration;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;

import static org.assertj.core.api.Assertions.assertThat;

class StorageConfigTest {

    private final ApplicationContextRunner contextRunner = new ApplicationContextRunner()
            .withConfiguration(AutoConfigurations.of(RestClientAutoConfiguration.class, StorageConfig.class));

    @Test
    @DisplayName("Registers LocalStorageService as FileStorageService by default when no property is set")
    void defaultConfiguration_RegistersLocalStorageService() {
        contextRunner.run(context -> {
            assertThat(context).hasSingleBean(FileStorageService.class);
            assertThat(context).getBean(FileStorageService.class).isInstanceOf(LocalStorageService.class);
        });
    }

    @Test
    @DisplayName("Registers LocalStorageService when app.storage.provider=local")
    void localProvider_RegistersLocalStorageService() {
        contextRunner
                .withPropertyValues("app.storage.provider=local")
                .run(context -> {
                    assertThat(context).hasSingleBean(FileStorageService.class);
                    assertThat(context).getBean(FileStorageService.class).isInstanceOf(LocalStorageService.class);
                });
    }

    @Test
    @DisplayName("Registers SupabaseStorageService when app.storage.provider=supabase and credentials are provided")
    void supabaseProvider_RegistersSupabaseStorageService() {
        contextRunner
                .withPropertyValues(
                        "app.storage.provider=supabase",
                        "app.storage.supabase.url=https://test.supabase.co",
                        "app.storage.supabase.service-role-key=test-key-12345",
                        "app.storage.supabase.bucket=campuslms-private"
                )
                .run(context -> {
                    assertThat(context).hasSingleBean(FileStorageService.class);
                    assertThat(context).getBean(FileStorageService.class).isInstanceOf(SupabaseStorageService.class);
                });
    }

    @Test
    @DisplayName("Fails startup with descriptive exception when app.storage.provider=supabase but URL is missing")
    void supabaseProvider_FailsFastIfUrlMissing() {
        contextRunner
                .withPropertyValues(
                        "app.storage.provider=supabase",
                        "app.storage.supabase.service-role-key=test-key-12345"
                )
                .run(context -> {
                    assertThat(context).hasFailed();
                    assertThat(context.getStartupFailure())
                            .hasRootCauseInstanceOf(IllegalStateException.class)
                            .hasRootCauseMessage("app.storage.supabase.url (or SUPABASE_URL) must be configured when app.storage.provider=supabase");
                });
    }

    @Test
    @DisplayName("Fails startup with descriptive exception when app.storage.provider=supabase but service role key is missing")
    void supabaseProvider_FailsFastIfKeyMissing() {
        contextRunner
                .withPropertyValues(
                        "app.storage.provider=supabase",
                        "app.storage.supabase.url=https://test.supabase.co"
                )
                .run(context -> {
                    assertThat(context).hasFailed();
                    assertThat(context.getStartupFailure())
                            .hasRootCauseInstanceOf(IllegalStateException.class)
                            .hasRootCauseMessage("app.storage.supabase.service-role-key (or SUPABASE_SERVICE_ROLE_KEY) must be configured when app.storage.provider=supabase");
                });
    }
}
