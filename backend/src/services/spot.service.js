const path = require("path");
const prisma = require("../config/prisma");
const { formatSpotSummary, formatSpotDetail } = require("../utils/spot.formatter");

let _cachedSpots = null;
const getFallbackSpots = () => {
  if (!_cachedSpots) {
    try {
      _cachedSpots = require(path.join(__dirname, "../../data/spots_dataset.json"));
    } catch (_) {
      _cachedSpots = [];
    }
  }
  return _cachedSpots;
};

const findSpots = async ({ category, search }) => {
  const where = {};

  if (category && category !== "Semua") {
    where.category = { equals: category, mode: "insensitive" };
  }

  if (search && search.trim() !== "") {
    where.OR = [
      { name: { contains: search, mode: "insensitive" } },
      { address: { contains: search, mode: "insensitive" } },
      { area: { contains: search, mode: "insensitive" } },
    ];
  }

  try {
    const spots = await prisma.spot.findMany({
      where,
      orderBy: { createdAt: "desc" },
      include: {
        reviews: { select: { rating: true } },
        crowdReports: {
          orderBy: { reportedAt: "desc" },
          take: 1,
          include: { user: { select: { name: true } } },
        },
      },
    });
    const formatted = spots.map(formatSpotSummary);
    if (formatted.length > 0 && !category && !search) _cachedSpots = formatted;
    return formatted;
  } catch (err) {
    console.warn("Supabase query fallback to dataset:", err.message);
    const fallback = getFallbackSpots();
    return fallback.filter((s) => {
      if (category && category !== "Semua" && s.category.toLowerCase() !== category.toLowerCase()) return false;
      if (search && search.trim() !== "") {
        const q = search.toLowerCase();
        return (s.name || "").toLowerCase().includes(q) || (s.address || "").toLowerCase().includes(q) || (s.area || "").toLowerCase().includes(q);
      }
      return true;
    });
  }
};

const findSpotById = async (id) => {
  try {
    const spot = await prisma.spot.findUnique({
      where: { id },
      include: {
        reviews: {
          orderBy: { createdAt: "desc" },
          include: {
            user: {
              select: { id: true, name: true, nim: true, prodi: true, username: true },
            },
          },
        },
        crowdReports: {
          orderBy: { reportedAt: "desc" },
          take: 1,
          include: { user: { select: { name: true } } },
        },
      },
    });

    if (spot) return formatSpotDetail(spot);
  } catch (err) {
    console.warn("Supabase findSpotById fallback:", err.message);
  }

  const fallback = getFallbackSpots().find((s) => s.id === id);
  return fallback || null;
};

const createSpotRecord = async (payload) => {
  return prisma.spot.create({
    data: {
      name: payload.name,
      category: payload.category,
      address: payload.address,
      area: payload.area || "Sleman",
      latitude: parseFloat(payload.latitude),
      longitude: parseFloat(payload.longitude),
      wifiSpeed: payload.wifiSpeed || "50 Mbps",
      powerOutlets: payload.powerOutlets || "Banyak Stopkontak",
      noiseLevel: payload.noiseLevel || "Tenang (Zona Belajar)",
      musholla: payload.musholla || "Tersedia Bersih",
      parkingFee: payload.parkingFee || "Motor Rp 2.000",
      openingHours: payload.openingHours || "08:00 - 24:00 WIB",
      crowdStatus: payload.crowdStatus || "Sepi",
      imageUrl: payload.imageUrl || "https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=800&auto=format&fit=crop&q=80",
      priceRange: payload.priceRange || "~Rp 20.000/orang",
    },
  });
};

const updateSpotCrowd = async (id, status, userId, wifiSpeedMeasured) => {
  const updateData = { crowdStatus: status };
  if (wifiSpeedMeasured && wifiSpeedMeasured.trim()) {
    updateData.wifiSpeed = wifiSpeedMeasured.trim();
  }

  const updatedSpot = await prisma.spot.update({
    where: { id },
    data: updateData,
  });

  let validUserId = null;
  if (userId) {
    const user = await prisma.user.findUnique({ where: { id: parseInt(userId, 10) } });
    if (user) validUserId = user.id;
  }

  await prisma.crowdReport.create({
    data: {
      spotId: id,
      status,
      wifiSpeedMeasured: wifiSpeedMeasured || null,
      userId: validUserId,
    },
  });

  return updatedSpot;
};

const createSpotReview = async (spotId, userId, rating, comment) => {
  let validUserId = null;
  if (userId) {
    const user = await prisma.user.findUnique({ where: { id: parseInt(userId, 10) } });
    if (user) {
      validUserId = user.id;
    } else {
      const fallbackUser = await prisma.user.findFirst();
      if (fallbackUser) validUserId = fallbackUser.id;
    }
  } else {
    const fallbackUser = await prisma.user.findFirst();
    if (fallbackUser) validUserId = fallbackUser.id;
  }

  const recent = await prisma.review.findFirst({
    where: {
      spotId,
      userId: validUserId,
      comment: comment.trim(),
      createdAt: { gte: new Date(Date.now() - 5000) },
    },
    include: {
      user: {
        select: { id: true, name: true, nim: true, prodi: true, username: true },
      },
    },
  });
  if (recent) return recent;

  return prisma.review.create({
    data: {
      spotId,
      userId: validUserId,
      rating: Math.max(1, Math.min(5, rating)),
      comment: comment.trim(),
    },
    include: {
      user: {
        select: { id: true, name: true, nim: true, prodi: true, username: true },
      },
    },
  });
};

module.exports = {
  findSpots,
  findSpotById,
  createSpotRecord,
  updateSpotCrowd,
  createSpotReview,
};
