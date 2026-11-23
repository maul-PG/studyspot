const authService = require("../services/auth.service");
const { success, error } = require("../utils/response.util");

const register = async (req, res) => {
  try {
    const { name, nim, email, username, password } = req.body;
    if (!name || !nim || !email || !username || !password) {
      return error(res, "Seluruh kolom wajib diisi.", 400);
    }

    const user = await authService.registerUser(req.body);
    return success(res, user, "Registrasi berhasil. Kode OTP telah dikirim ke email.", 201);
  } catch (err) {
    return error(res, err.message || "Kesalahan server saat registrasi.", err.statusCode || 500);
  }
};

const verifyOtp = async (req, res) => {
  try {
    const { email, otpCode } = req.body;
    if (!email || !otpCode) {
      return error(res, "Email dan kode OTP wajib diisi.", 400);
    }

    const result = await authService.verifyUserOtp(email, otpCode);
    return success(res, result, "Verifikasi akun berhasil.");
  } catch (err) {
    return error(res, err.message || "Kesalahan server saat verifikasi OTP.", err.statusCode || 500);
  }
};

const resendOtp = async (req, res) => {
  try {
    const { email } = req.body;
    if (!email) return error(res, "Email wajib diisi.", 400);

    await authService.resendUserOtp(email);
    return success(res, null, "Kode OTP baru telah dikirim ke email.");
  } catch (err) {
    return error(res, err.message || "Kesalahan server saat mengirim ulang OTP.", err.statusCode || 500);
  }
};

const login = async (req, res) => {
  try {
    const { username, password } = req.body;
    if (!username || !password) {
      return error(res, "Username dan password wajib diisi.", 400);
    }

    const result = await authService.authenticateUser(username, password);
    return success(res, result, "Login berhasil.");
  } catch (err) {
    return error(res, err.message || "Kesalahan server saat login.", err.statusCode || 500, err.data || null);
  }
};

const getProfile = async (req, res) => {
  try {
    const id = parseInt(req.params.id, 10);
    if (isNaN(id)) return error(res, "ID pengguna tidak valid.", 400);

    const user = await authService.getUserProfile(id);
    if (!user) return error(res, "Pengguna tidak ditemukan.", 404);

    return success(res, user, "Berhasil memuat profil pengguna.");
  } catch (err) {
    return error(res, "Kesalahan server saat memuat profil.");
  }
};

const updateProfile = async (req, res) => {
  try {
    const id = parseInt(req.params.id, 10);
    if (isNaN(id)) return error(res, "ID pengguna tidak valid.", 400);

    const updated = await authService.updateUserProfile(id, req.body);
    return success(res, updated, "Profil berhasil diperbarui.");
  } catch (err) {
    return error(res, err.message || "Kesalahan server saat memperbarui profil.", err.statusCode || 500);
  }
};

const forgotPassword = async (req, res) => {
  try {
    const { identifier } = req.body;
    if (!identifier) return error(res, "Email atau NIM wajib diisi.", 400);

    const data = await authService.requestPasswordReset(identifier);
    return success(res, data, "Kode OTP pemulihan sandi telah dikirim ke email.");
  } catch (err) {
    return error(res, err.message || "Kesalahan server saat meminta pemulihan sandi.", err.statusCode || 500);
  }
};

const resetPassword = async (req, res) => {
  try {
    const { email, otpCode, newPassword } = req.body;
    if (!email || !otpCode || !newPassword) {
      return error(res, "Data belum lengkap.", 400);
    }

    await authService.resetUserPassword(email, otpCode, newPassword);
    return success(res, null, "Kata sandi berhasil diperbarui.");
  } catch (err) {
    return error(res, err.message || "Kesalahan server saat memperbarui sandi.", err.statusCode || 500);
  }
};

module.exports = {
  register,
  verifyOtp,
  resendOtp,
  login,
  getProfile,
  updateProfile,
  forgotPassword,
  resetPassword,
};
