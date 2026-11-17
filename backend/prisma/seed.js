require('dotenv').config();
const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');

const prisma = new PrismaClient();

const initialSpots = [
  {
    name: 'Ekologi Desk & Coffee',
    category: 'Coworking',
    address: 'Jl. Pandean Sari Blok IV No.10A, Condongcatur',
    area: 'Condongcatur',
    latitude: -7.75982,
    longitude: 110.40915,
    wifi_speed: '85 Mbps',
    power_outlets: 'Tiap Meja',
    noise_level: 'Zona Tenang (<45dB)',
    musholla: 'Lantai 2 Terpisah',
    parking_fee: 'Gratis Mahasiswa',
    opening_hours: '08:00 - 24:00 WIB',
    crowd_status: 'Sepi',
  },
  {
    name: 'Perpustakaan Pusat UPN Veteran',
    category: 'Perpus',
    address: 'Jl. SWK 104 Ringroad Utara, Condongcatur',
    area: 'Condongcatur',
    latitude: -7.76180,
    longitude: 110.40820,
    wifi_speed: '120 Mbps',
    power_outlets: 'Lantai 2',
    noise_level: 'Sangat Hening (<35dB)',
    musholla: 'Tersedia Lengkap',
    parking_fee: 'Gratis Mahasiswa',
    opening_hours: '07:30 - 18:00 WIB',
    crowd_status: 'Sedang',
  },
  {
    name: 'Antologi Collaboractive Space',
    category: 'Coworking',
    address: 'Jl. Tawangsari Gg. Gayamsari II No.9B, Caturtunggal',
    area: 'Caturtunggal',
    latitude: -7.77123,
    longitude: 110.38914,
    wifi_speed: '90 Mbps',
    power_outlets: 'Tiap Meja',
    noise_level: 'Zona Diskusi Santai',
    musholla: 'Tersedia Lantai 1',
    parking_fee: 'Rp 2.000',
    opening_hours: '09:00 - 22:00 WIB',
    crowd_status: 'Sepi',
  },
  {
    name: 'Couvee Kaliurang',
    category: 'Kafe',
    address: 'Jl. Kaliurang KM 5.2, Caturtunggal, Depok, Sleman',
    area: 'Kaliurang',
    latitude: -7.76510,
    longitude: 110.38310,
    wifi_speed: '75 Mbps',
    power_outlets: 'Banyak Stopkontak',
    noise_level: 'Zona Kafe Musik Pelan',
    musholla: 'Tersedia Terpisah',
    parking_fee: 'Gratis Mahasiswa',
    opening_hours: '08:00 - 00:00 WIB',
    crowd_status: 'Sedang',
  },
  {
    name: 'Loko Coffee Shop',
    category: 'Kafe',
    address: 'Jl. Ps. Kembang, Sosromenduran, Gedong Tengen',
    area: 'Malioboro',
    latitude: -7.78920,
    longitude: 110.36450,
    wifi_speed: '65 Mbps',
    power_outlets: 'Area Tertentu',
    noise_level: 'Zona Kafe Ramai',
    musholla: 'Tersedia di Stasiun',
    parking_fee: 'Rp 3.000',
    opening_hours: '24 Jam Nonstop',
    crowd_status: 'Penuh',
  },
];

async function main() {
  console.log('[Seed] Checking Supabase database...');

  const count = await prisma.spot.count();
  if (count === 0) {
    console.log('[Seed] Seeding spots into Supabase...');
    for (const spot of initialSpots) {
      await prisma.spot.create({ data: spot });
    }
    console.log('[Seed] 5 spots seeded successfully.');
  } else {
    console.log(`[Seed] Supabase already has ${count} spots.`);
  }

  const userCount = await prisma.user.count();
  if (userCount === 0) {
    console.log('[Seed] Seeding student users...');
    const passwordHash = await bcrypt.hash('password123', 10);

    await prisma.user.create({
      data: {
        name: 'Juan Titisan',
        nim: '124240147',
        prodi: 'Sistem Informasi',
        email: '124240147@upnyk.ac.id',
        username: 'juan',
        password: passwordHash,
        is_verified: true,
      },
    });

    await prisma.user.create({
      data: {
        name: "Rafi'i Maulana",
        nim: '124240138',
        prodi: 'Sistem Informasi',
        email: '124240138@upnyk.ac.id',
        username: 'rafii_138',
        password: passwordHash,
        is_verified: true,
      },
    });
    console.log('[Seed] 2 student users seeded successfully.');
  } else {
    console.log(`[Seed] Supabase already has ${userCount} users.`);
  }
}

main()
  .catch((e) => {
    console.error('[Seed Error]', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
