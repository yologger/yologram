package link.yologram.api.config.security

import org.springframework.boot.context.properties.ConfigurationProperties

@ConfigurationProperties(prefix = "yologram.auth.admin-jwt")
data class AdminJwtProperties(
    val secret: String,
    val expire: Long,
    val issuer: String,
    val audience: String,
)
