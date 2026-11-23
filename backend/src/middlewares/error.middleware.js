const notFoundHandler = (req, res) => {
  res.status(404).json({
    success: false,
    data: null,
    message: `Endpoint ${req.method} ${req.originalUrl} tidak ditemukan.`,
  });
};

const errorHandler = (err, req, res, next) => {
  console.error("Unhandled Server Error:", err);
  res.status(err.statusCode || 500).json({
    success: false,
    data: null,
    message: err.message || "Terjadi kesalahan internal pada server.",
  });
};

module.exports = { notFoundHandler, errorHandler };
