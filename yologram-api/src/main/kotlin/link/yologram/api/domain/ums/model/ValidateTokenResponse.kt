package link.yologram.api.domain.ums.model

data class ValidateTokenResponse(
    val uid: Long,
    val email: String,
    val name: String,
    val nickname: String,
)
