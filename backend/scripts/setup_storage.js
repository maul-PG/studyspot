const prisma = require("../src/config/prisma");

async function setupBucket() {
  try {
    await prisma.$executeRawUnsafe(`
      INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
      VALUES ('spots', 'spots', true, 5242880, ARRAY['image/webp', 'image/jpeg', 'image/png'])
      ON CONFLICT (id) DO UPDATE SET public = true;
    `);

    const buckets = await prisma.$queryRawUnsafe("SELECT id, name, public FROM storage.buckets;");
    console.log("Updated Buckets:", buckets);
  } catch (err) {
    console.error("Error setting up bucket:", err);
  } finally {
    await prisma.$disconnect();
  }
}

setupBucket();
