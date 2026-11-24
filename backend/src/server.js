const dns = require("dns");
try { dns.setServers(["8.8.8.8", "1.1.1.1"]); } catch (_) {}
require("dotenv").config();
const express = require("express");
const path = require("path");
const cors = require("cors");
const apiRoutes = require("./routes/api.routes");
const { notFoundHandler, errorHandler } = require("./middlewares/error.middleware");

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json({ limit: "25mb" }));
app.use(express.urlencoded({ extended: true, limit: "25mb" }));
app.use("/public", express.static(path.join(__dirname, "../public")));

app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "StudySpot API v1.0.0 is running",
    endpoints: {
      auth: "/api/auth",
      spots: "/api/spots",
      health: "/api/health",
    },
  });
});

app.use("/api", apiRoutes);

app.use(notFoundHandler);
app.use(errorHandler);

if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`StudySpot API server listening on http://localhost:${PORT}`);
  });
}

module.exports = app;
