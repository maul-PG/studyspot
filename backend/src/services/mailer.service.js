const nodemailer = require("nodemailer");

const createTransporter = () => {
  const host = process.env.SMTP_HOST || "smtp.gmail.com";
  const port = parseInt(process.env.SMTP_PORT || "587", 10);
  const user = process.env.SMTP_USER;
  const pass = process.env.SMTP_PASS;

  if (!user || !pass) {
    return null;
  }

  return nodemailer.createTransport({
    host,
    port,
    secure: port === 465,
    auth: { user, pass },
  });
};

const sendOtpMail = async ({ to, subject, title, otpCode, name }) => {
  const transporter = createTransporter();

  if (!transporter) {
    console.log(`[MAIL FALLBACK] OTP untuk ${to}: ${otpCode} (${subject})`);
    return true;
  }

  const html = `
    <div style="font-family: sans-serif; max-width: 500px; margin: 0 auto; padding: 24px; border: 1px solid #D8DCD6; border-radius: 8px;">
      <h2 style="color: #111412; margin-bottom: 8px;">StudySpot</h2>
      <p style="color: #525954; font-size: 14px;">Halo ${name || "Mahasiswa"},</p>
      <p style="color: #525954; font-size: 14px;">${title}</p>
      <div style="text-align: center; margin: 24px 0;">
        <span style="display: inline-block; font-size: 32px; font-weight: 700; letter-spacing: 6px; color: #111412; background: #F8F9F7; padding: 12px 24px; border-radius: 6px; border: 1px solid #E4E7E2;">
          ${otpCode}
        </span>
      </div>
      <p style="color: #8A918B; font-size: 12px; margin-top: 16px;">Kode ini hanya berlaku selama 5 menit. Jangan bagikan kode ini kepada siapa pun.</p>
    </div>
  `;

  try {
    await transporter.sendMail({
      from: `"StudySpot" <${process.env.SMTP_USER}>`,
      to,
      subject,
      html,
    });
    return true;
  } catch (error) {
    console.error(`Gagal mengirim email ke ${to}:`, error.message);
    console.log(`[MAIL FALLBACK] OTP untuk ${to}: ${otpCode}`);
    return true;
  }
};

const sendRegistrationOtp = async (email, otpCode, name) => {
  return sendOtpMail({
    to: email,
    subject: "Kode Verifikasi Pendaftaran Akun StudySpot",
    title: "Gunakan kode OTP berikut untuk memverifikasi akun StudySpot Anda:",
    otpCode,
    name,
  });
};

const sendPasswordResetOtp = async (email, otpCode, name) => {
  return sendOtpMail({
    to: email,
    subject: "Kode Pemulihan Kata Sandi StudySpot",
    title: "Kami menerima permintaan pengaturan ulang kata sandi. Masukkan kode OTP berikut:",
    otpCode,
    name,
  });
};

module.exports = {
  sendRegistrationOtp,
  sendPasswordResetOtp,
};
