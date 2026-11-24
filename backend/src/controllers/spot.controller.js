const spotService = require("../services/spot.service");
const { saveBase64Images } = require("../utils/upload.util");
const { success, error } = require("../utils/response.util");

const getAllSpots = async (req, res) => {
  try {
    const { category, search } = req.query;
    const spots = await spotService.findSpots({ category, search });
    return success(res, spots, "Berhasil memuat daftar tempat nugas.");
  } catch (err) {
    console.error("Get All Spots Error:", err);
    return error(res, "Kesalahan server saat memuat data tempat nugas.");
  }
};

const getSpotById = async (req, res) => {
  try {
    const id = parseInt(req.params.id, 10);
    if (isNaN(id)) return error(res, "ID tempat tidak valid.", 400);

    const spot = await spotService.findSpotById(id);
    if (!spot) return error(res, "Tempat nugas tidak ditemukan.", 404);

    return success(res, spot, "Berhasil memuat detail tempat nugas.");
  } catch (err) {
    console.error("Get Spot By ID Error:", err);
    return error(res, "Kesalahan server saat memuat detail tempat nugas.");
  }
};

const createSpot = async (req, res) => {
  try {
    const { name, category, address, latitude, longitude } = req.body;
    if (!name || !category || !address || latitude == null || longitude == null) {
      return error(res, "Data wajib tempat nugas belum lengkap.", 400);
    }

    const spot = await spotService.createSpotRecord(req.body);
    return success(res, spot, "Tempat nugas berhasil ditambahkan ke katalog.", 201);
  } catch (err) {
    console.error("Create Spot Error:", err);
    return error(res, "Kesalahan server saat menambah tempat nugas.");
  }
};

const updateCrowdStatus = async (req, res) => {
  try {
    const id = parseInt(req.params.id, 10);
    const { status, userId, wifiSpeedMeasured } = req.body;

    if (isNaN(id) || !["Sepi", "Sedang", "Ramai", "Penuh"].includes(status)) {
      return error(res, "Status harus Sepi, Sedang, Ramai, atau Penuh.", 400);
    }

    const updated = await spotService.updateSpotCrowd(id, status, userId, wifiSpeedMeasured);
    return success(res, updated, "Status keramaian berhasil diperbarui.");
  } catch (err) {
    console.error("Update Crowd Error:", err);
    return error(res, "Kesalahan server saat memperbarui keramaian.");
  }
};

const addReview = async (req, res) => {
  try {
    const spotId = parseInt(req.params.id, 10);
    const { userId, rating, comment } = req.body;

    if (isNaN(spotId) || !userId || !rating || !comment || !comment.trim()) {
      return error(res, "User ID, rating (1-5), dan komentar wajib diisi.", 400);
    }

    const review = await spotService.createSpotReview(
      spotId,
      parseInt(userId, 10),
      parseInt(rating, 10),
      comment
    );

    const formatted = {
      ...review,
      userName: review.user?.name || "Mahasiswa",
      userNim: review.user?.nim || "",
    };

    return success(res, formatted, "Ulasan berhasil dikirimkan.", 201);
  } catch (err) {
    console.error("Add Review Error:", err);
    return error(res, "Kesalahan server saat mengirim ulasan.");
  }
};

const uploadSpotPhotos = async (req, res) => {
  try {
    const { images } = req.body;
    if (!images || !Array.isArray(images) || images.length === 0) {
      return error(res, "Pilih minimal 1 gambar (maksimal 5).", 400);
    }

    const urls = await saveBase64Images(images.slice(0, 5));
    return success(res, { urls }, "Foto tempat berhasil diunggah.");
  } catch (err) {
    console.error("Upload Photos Error:", err);
    return error(res, "Kesalahan server saat mengunggah foto.");
  }
};

module.exports = {
  getAllSpots,
  getSpotById,
  createSpot,
  updateCrowdStatus,
  addReview,
  uploadSpotPhotos,
};
