const prisma = require('../config/db');

exports.getSpots = async (req, res) => {
  try {
    const { category, search } = req.query;
    const where = {};

    if (category && category !== 'Semua') {
      where.category = { contains: category, mode: 'insensitive' };
    }

    if (search) {
      where.OR = [
        { name: { contains: search, mode: 'insensitive' } },
        { address: { contains: search, mode: 'insensitive' } },
        { area: { contains: search, mode: 'insensitive' } },
      ];
    }

    const spots = await prisma.spot.findMany({
      where,
      include: {
        reviews: { orderBy: { created_at: 'desc' }, take: 10 },
      },
      orderBy: { id: 'asc' },
    });

    const mapped = spots.map((s) => {
      const avg = s.reviews.length
        ? s.reviews.reduce((acc, r) => acc + r.rating, 0) / s.reviews.length
        : 4.8;
      return {
        id: s.id,
        name: s.name,
        category: s.category,
        address: s.address,
        area: s.area || 'Condongcatur',
        latitude: s.latitude,
        longitude: s.longitude,
        wifiSpeed: s.wifi_speed,
        powerOutlets: s.power_outlets,
        noiseLevel: s.noise_level,
        musholla: s.musholla,
        parkingFee: s.parking_fee,
        openingHours: s.opening_hours,
        crowdStatus: s.crowd_status,
        rating: parseFloat(avg.toFixed(1)),
        reviewCount: s.reviews.length,
        imageUrl: s.image_url || '',
        reviews: s.reviews.map((r) => ({
          id: r.id,
          authorName: 'Mahasiswa StudySpot',
          authorNim: '124240147',
          rating: r.rating.toDouble ? r.rating.toDouble() : r.rating,
          comment: r.comment,
          timeAgo: 'Baru saja',
        })),
      };
    });

    return res.json({ success: true, data: mapped });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

exports.getSpotById = async (req, res) => {
  try {
    const id = parseInt(req.params.id, 10);
    const s = await prisma.spot.findUnique({
      where: { id },
      include: { reviews: { orderBy: { created_at: 'desc' } } },
    });
    if (!s) return res.status(404).json({ success: false, message: 'Tempat tidak ditemukan.' });

    const avg = s.reviews.length
      ? s.reviews.reduce((acc, r) => acc + r.rating, 0) / s.reviews.length
      : 4.8;

    return res.json({
      success: true,
      data: {
        id: s.id,
        name: s.name,
        category: s.category,
        address: s.address,
        area: s.area || 'Condongcatur',
        latitude: s.latitude,
        longitude: s.longitude,
        wifiSpeed: s.wifi_speed,
        powerOutlets: s.power_outlets,
        noiseLevel: s.noise_level,
        musholla: s.musholla,
        parkingFee: s.parking_fee,
        openingHours: s.opening_hours,
        crowdStatus: s.crowd_status,
        rating: parseFloat(avg.toFixed(1)),
        reviewCount: s.reviews.length,
        imageUrl: s.image_url || '',
        reviews: s.reviews.map((r) => ({
          id: r.id,
          authorName: 'Mahasiswa StudySpot',
          authorNim: '124240147',
          rating: r.rating,
          comment: r.comment,
          timeAgo: 'Baru saja',
        })),
      },
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

exports.createSpot = async (req, res) => {
  try {
    const {
      name, category, address, area, latitude, longitude,
      wifiSpeed, powerOutlets, noiseLevel, musholla, parkingFee,
      openingHours, crowdStatus, imageUrl,
    } = req.body;

    const spot = await prisma.spot.create({
      data: {
        name,
        category,
        address,
        area: area || 'Condongcatur',
        latitude: parseFloat(latitude) || -7.75982,
        longitude: parseFloat(longitude) || 110.40915,
        wifi_speed: wifiSpeed || '85 Mbps',
        power_outlets: powerOutlets || 'Tiap Meja',
        noise_level: noiseLevel || 'Zona Tenang (<45dB)',
        musholla: musholla || 'Lantai 2 Terpisah',
        parking_fee: parkingFee || 'Gratis Mahasiswa',
        opening_hours: openingHours || '08:00 - 24:00 WIB',
        crowd_status: crowdStatus || 'Sepi',
        image_url: imageUrl || '',
      },
    });

    return res.status(201).json({ success: true, message: 'Tempat berhasil ditambahkan.', data: spot });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

exports.updateCrowd = async (req, res) => {
  try {
    const spotId = parseInt(req.params.id, 10);
    const { status, userId, wifiSpeedMeasured } = req.body;

    const spot = await prisma.spot.update({
      where: { id: spotId },
      data: { crowd_status: status },
    });

    await prisma.crowdReport.create({
      data: {
        status,
        spot_id: spotId,
        user_id: userId ? parseInt(userId, 10) : null,
        wifi_speed_measured: wifiSpeedMeasured || null,
      },
    });

    return res.json({ success: true, message: 'Status keramaian berhasil diperbarui.', data: spot });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

exports.addReview = async (req, res) => {
  try {
    const spotId = parseInt(req.params.id, 10);
    const { userId, rating, comment } = req.body;

    const review = await prisma.review.create({
      data: {
        spot_id: spotId,
        user_id: userId ? parseInt(userId, 10) : null,
        rating: parseInt(rating, 10),
        comment,
      },
    });

    return res.status(201).json({ success: true, message: 'Ulasan berhasil disimpan.', data: review });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};
