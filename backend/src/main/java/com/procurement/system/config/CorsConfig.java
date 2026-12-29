
package com.procurement.system.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class CorsConfig implements WebMvcConfigurer {

    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/api/**")
                .allowedOriginPatterns(
                    "http://localhost:4200",
                    "http://127.0.0.1:4200",
                    "https://*.vercel.app",
                    "https://*.netlify.app",
                    "https://*.onrender.com",
                    "https://procurement-management-system-lh847ava7-vaishnavi-3989.vercel.app",
                    "https://agent-6b0b0b55f67644c--celebrated-mandazi-62cd3f.netlify.app"
                )
                .allowedMethods("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS")
                .allowedHeaders("*")
                .allowCredentials(true)
                .maxAge(3600);
    }
}
