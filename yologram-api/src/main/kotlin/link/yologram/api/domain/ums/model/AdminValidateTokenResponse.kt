package link.yologram.api.domain.ums.model

import link.yologram.api.domain.ums.enum.AdminUserRole

data class AdminValidateTokenResponse(
    val uid: Long,
    val email: String,
    val name: String,
    val role: AdminUserRole,
)
