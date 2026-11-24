const prisma = require("../src/config/prisma");

async function updateUrls() {
  const result = await prisma.$executeRawUnsafe(
    "UPDATE spots SET image_url = '/public/spots/spot_' || id || '.webp';"
  );
  console.log(`Updated ${result} rows in 1 query!`);
  const sample = await prisma.spot.findFirst({ select: { id: true, name: true, imageUrl: true } });
  console.log("Sample:", sample);
  await prisma.$disconnect();
}

updateUrls().catch(e => {
  console.error("Error:", e);
  process.exit(1);
});
