const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const prisma = require("../config/prisma");
const mailer = require("./mailer.service");

const JWT_SECRET = process.env.JWT_SECRET || "studyspot_secret_key_2026";
const generateOtp = () => Math.floor(100000 + Math.random() * 900000).toString();
const getExpiry = () => new Date(Date.now() + 5 * 60 * 1000);

const registerUser = async (data) => {
  const { name, nim, prodi, email, username, password } = data;
  const existing = await prisma.user.findFirst({
    where: { OR: [{ username }, { email }, { nim }] },
  });

  if (existing) {
    if (!existing.isVerified) {
      const otpCode = generateOtp();
      await prisma.user.update({
        where: { id: existing.id },
        data: { otpCode, otpExpiresAt: getExpiry() },
      });
      mailer.sendRegistrationOtp(existing.email, otpCode, existing.name).catch(() => {});
      return {
        id: existing.id,
        name: existing.name,
        nim: existing.nim,
        prodi: existing.prodi,
        email: existing.email,
        username: existing.username,
      };
    }
    const field = existing.username === username ? "Username" : existing.email === email ? "Email" : "NIM";
    const err = new Error(`${field} sudah terdaftar.`);
    err.statusCode = 409;
    throw err;
  }

  const hashedPassword = await bcrypt.hash(password, 10);
  const otpCode = generateOtp();

  const user = await prisma.user.create({
    data: {
      name,
      nim,
      prodi: prodi || "Sistem Informasi",
      email,
      username,
      password: hashedPassword,
      isVerified: false,
      otpCode,
      otpExpiresAt: getExpiry(),
    },
    select: { id: true, name: true, nim: true, prodi: true, email: true, username: true },
  });

  mailer.sendRegistrationOtp(email, otpCode, name).catch(() => {});
  return user;
};

const verifyUserOtp = async (email, otpCode) => {
  const user = await prisma.user.findUnique({ where: { email } });
  const isInvalid = !user || user.otpCode !== otpCode || !user.otpExpiresAt || user.otpExpiresAt < new Date();

  if (isInvalid) {
    const err = new Error("Kode OTP tidak cocok atau telah kedaluwarsa.");
    err.statusCode = 400;
    throw err;
  }

  const updated = await prisma.user.update({
    where: { email },
    data: { isVerified: true, otpCode: null, otpExpiresAt: null },
    select: { id: true, name: true, nim: true, prodi: true, email: true, username: true },
  });

  const token = jwt.sign({ id: user.id, username: user.username, nim: user.nim }, JWT_SECRET, { expiresIn: "7d" });
  return { ...updated, token };
};

const resendUserOtp = async (email) => {
  const user = await prisma.user.findUnique({ where: { email } });
  if (!user) {
    const err = new Error("Pengguna tidak ditemukan.");
    err.statusCode = 404;
    throw err;
  }

  const otpCode = generateOtp();
  await prisma.user.update({ where: { email }, data: { otpCode, otpExpiresAt: getExpiry() } });
  mailer.sendRegistrationOtp(email, otpCode, user.name).catch(() => {});
};

const authenticateUser = async (username, password) => {
  const user = await prisma.user.findFirst({
    where: { OR: [{ username }, { email: username }] },
  });

  if (!user || !(await bcrypt.compare(password, user.password))) {
    const err = new Error("Username atau password salah.");
    err.statusCode = 401;
    throw err;
  }

  if (!user.isVerified) {
    const err = new Error("Akun belum diverifikasi. Silakan masukkan kode OTP.");
    err.statusCode = 403;
    err.data = { isVerified: false, email: user.email };
    throw err;
  }

  const token = jwt.sign({ id: user.id, username: user.username, nim: user.nim }, JWT_SECRET, { expiresIn: "7d" });
  return {
    id: user.id,
    name: user.name,
    nim: user.nim,
    prodi: user.prodi,
    email: user.email,
    username: user.username,
    token,
  };
};

const getUserProfile = async (id) => {
  return prisma.user.findUnique({
    where: { id },
    select: { id: true, name: true, nim: true, prodi: true, email: true, username: true, createdAt: true },
  });
};

const updateUserProfile = async (id, data) => {
  const { name, prodi, username, password } = data;
  const updateData = {};
  if (name) updateData.name = name;
  if (prodi) updateData.prodi = prodi;
  if (username) updateData.username = username;
  if (password && password.trim()) updateData.password = await bcrypt.hash(password, 10);

  return prisma.user.update({
    where: { id },
    data: updateData,
    select: { id: true, name: true, nim: true, prodi: true, email: true, username: true },
  });
};

const requestPasswordReset = async (identifier) => {
  const user = await prisma.user.findFirst({
    where: { OR: [{ email: identifier }, { nim: identifier }] },
  });

  if (!user) {
    const err = new Error("Akun dengan data tersebut tidak ditemukan.");
    err.statusCode = 404;
    throw err;
  }

  const otpCode = generateOtp();
  await prisma.user.update({ where: { id: user.id }, data: { otpCode, otpExpiresAt: getExpiry() } });
  mailer.sendPasswordResetOtp(user.email, otpCode, user.name).catch(() => {});
  return { email: user.email };
};

const resetUserPassword = async (email, otpCode, newPassword) => {
  const user = await prisma.user.findUnique({ where: { email } });
  const isInvalid = !user || user.otpCode !== otpCode || !user.otpExpiresAt || user.otpExpiresAt < new Date();

  if (isInvalid) {
    const err = new Error("Kode OTP tidak cocok atau telah kedaluwarsa.");
    err.statusCode = 400;
    throw err;
  }

  const hashedPassword = await bcrypt.hash(newPassword, 10);
  await prisma.user.update({
    where: { email },
    data: { password: hashedPassword, otpCode: null, otpExpiresAt: null },
  });
};

module.exports = {
  registerUser,
  verifyUserOtp,
  resendUserOtp,
  authenticateUser,
  getUserProfile,
  updateUserProfile,
  requestPasswordReset,
  resetUserPassword,
};
