const express = require("express");
const authRoutes = require("./auth.routes");
const spotRoutes = require("./spot.routes");

const router = express.Router();

router.use("/auth", authRoutes);
router.use("/spots", spotRoutes);

router.get("/health", (req, res) => {
  res.json({ success: true, message: "StudySpot API v1.0.0 is healthy" });
});

module.exports = router;
