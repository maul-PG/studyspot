const nodemailer = require('nodemailer');

const transporter = nodemailer.createTransport({
  host: process.env.SMTP_HOST || 'smtp.gmail.com',
  port: parseInt(process.env.SMTP_PORT || '587', 10),
  secure: false,
  auth: {
    user: process.env.SMTP_USER,
    pass: process.env.SMTP_PASS,
  },
});

async function sendOtpEmail(toEmail, otpCode, context = 'Registrasi') {
  try {
    const info = await transporter.sendMail({
      from: `"StudySpot Yogyakarta" <${process.env.SMTP_USER}>`,
      to: toEmail,
      subject: `[StudySpot] Kode OTP ${context}: ${otpCode}`,
      html: `
        <div style="font-family: Arial, sans-serif; max-width: 480px; margin: 0 auto; padding: 20px; border: 1px solid #d8dcd6; border-radius: 8px;">
          <h2 style="color: #143D2B; margin-top: 0;">StudySpot Yogyakarta</h2>
          <p>Gunakan 6 digit kode OTP berikut untuk verifikasi <b>${context}</b> akun mahasiswa Anda:</p>
          <div style="background: #e7f0eb; padding: 14px; text-align: center; border-radius: 6px; font-size: 28px; font-weight: bold; letter-spacing: 6px; color: #143D2B;">
            ${otpCode}
          </div>
          <p style="color: #525954; font-size: 13px; margin-top: 16px;">
            Kode ini berlaku selama 5 menit. Jangan berikan kode ini kepada siapa pun.
          </p>
        </div>
      `,
    });
    return { success: true, messageId: info.messageId };
  } catch (err) {
    return { success: false, error: err.message };
  }
}

module.exports = { transporter, sendOtpEmail };
