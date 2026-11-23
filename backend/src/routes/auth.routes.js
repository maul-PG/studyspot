const express = require("express");
const auth = require("../controllers/auth.controller");
const verifyToken = require("../middlewares/auth.middleware");

const router = express.Router();

router.post("/register", auth.register);
router.post("/verify-otp", auth.verifyOtp);
router.post("/resend-otp", auth.resendOtp);
router.post("/login", auth.login);
router.get("/profile/:id", verifyToken, auth.getProfile);
router.put("/profile/:id", verifyToken, auth.updateProfile);
router.post("/forgot-password", auth.forgotPassword);
router.post("/reset-password", auth.resetPassword);

module.exports = router;
