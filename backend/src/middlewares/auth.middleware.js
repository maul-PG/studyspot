const jwt = require("jsonwebtoken");
const { error } = require("../utils/response.util");

const JWT_SECRET = process.env.JWT_SECRET || "studyspot_secret_key_2026";

const verifyToken = (req, res, next) => {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return error(res, "Akses ditolak. Token tidak disediakan.", 401);
  }

  const token = authHeader.split(" ")[1];
  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = decoded;
    return next();
  } catch (err) {
    return error(res, "Sesi kedaluwarsa atau token tidak valid.", 401);
  }
};

module.exports = verifyToken;
