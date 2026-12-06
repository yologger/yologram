package link.yologram.api.domain.ums.service

interface EmailSender {
    fun sendVerificationCode(to: String, code: String)
    fun sendUserPasswordResetCode(to: String, code: String)
}
