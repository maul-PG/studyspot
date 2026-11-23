const prisma = require("../config/prisma");
const { formatSpotSummary, formatSpotDetail } = require("../utils/spot.formatter");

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

  return spots.map(formatSpotSummary);
};

const findSpotById = async (id) => {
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

  return spot ? formatSpotDetail(spot) : null;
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

  await prisma.crowdReport.create({
    data: {
      spotId: id,
      status,
      wifiSpeedMeasured: wifiSpeedMeasured || null,
      userId: userId ? parseInt(userId, 10) : null,
    },
  });

  return updatedSpot;
};

const createSpotReview = async (spotId, userId, rating, comment) => {
  return prisma.review.create({
    data: {
      spotId,
      userId,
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
