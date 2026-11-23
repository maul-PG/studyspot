const fs = require("fs");
const path = require("path");
const { PrismaClient } = require("@prisma/client");
const bcrypt = require("bcryptjs");

const prisma = new PrismaClient();

async function seedUsers() {
  const password = await bcrypt.hash("password123", 10);
  const users = [
    {
      name: "Rafi'i Maulana",
      nim: "124240138",
      prodi: "Sistem Informasi",
      email: "rafii.124240138@student.upnyk.ac.id",
      username: "rafii",
      password,
      isVerified: true,
    },
    {
      name: "Juan Titisan",
      nim: "124240147",
      prodi: "Sistem Informasi",
      email: "juan.124240147@student.upnyk.ac.id",
      username: "juan",
      password,
      isVerified: true,
    },
    {
      name: "Budi Doremi",
      nim: "124240001",
      prodi: "Informatika",
      email: "budi@student.upnyk.ac.id",
      username: "budi123",
      password,
      isVerified: true,
    },
  ];

  for (const u of users) {
    await prisma.user.upsert({
      where: { username: u.username },
      update: {},
      create: u,
    });
  }
}

async function seedSpots() {
  const jsonPath = path.join(__dirname, "../data/spots_dataset.json");
  const dataset = JSON.parse(fs.readFileSync(jsonPath, "utf-8"));

  const records = dataset.map((item) => ({
    name: item.name,
    category: item.category,
    address: item.address,
    area: item.area,
    latitude: item.latitude,
    longitude: item.longitude,
    wifiSpeed: item.wifiSpeed,
    powerOutlets: item.powerOutlets,
    noiseLevel: item.noiseLevel,
    musholla: item.musholla,
    parkingFee: item.parkingFee,
    openingHours: item.openingHours,
    crowdStatus: item.crowdStatus,
    imageUrl: item.imageUrl,
    priceRange: item.priceRange,
  }));

  await prisma.spot.createMany({ data: records });
}

async function seedSampleActivity() {
  const user = await prisma.user.findFirst({ where: { username: "rafii" } });
  const spots = await prisma.spot.findMany({ take: 5, orderBy: { id: "asc" } });

  if (!user || !spots.length) return;

  const reviews = spots.map((s) => ({
    rating: 5,
    comment: `Tempat nugas ${s.name} nyaman sekali, stopkontak banyak dan Wi-Fi stabil.`,
    userId: user.id,
    spotId: s.id,
  }));

  const crowdReports = spots.map((s) => ({
    spotId: s.id,
    status: s.crowdStatus,
    wifiSpeedMeasured: s.wifiSpeed,
    userId: user.id,
  }));

  await prisma.review.createMany({ data: reviews });
  await prisma.crowdReport.createMany({ data: crowdReports });
}

async function main() {
  console.log("Memulai proses seeding database StudySpot...");
  await prisma.crowdReport.deleteMany();
  await prisma.review.deleteMany();
  await prisma.spot.deleteMany();

  await seedUsers();
  console.log("Users demo berhasil di-seed.");

  await seedSpots();
  console.log("98 Tempat nugas dari dataset .xlsx berhasil di-seed.");

  await seedSampleActivity();
  console.log("Ulasan dan laporan keramaian awal berhasil dibuat.");

  console.log("Seeding selesai dengan sukses!");
}

main()
  .catch((e) => {
    console.error("Gagal melakukan seed:", e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
