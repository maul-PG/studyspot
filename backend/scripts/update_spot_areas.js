const prisma = require("../src/config/prisma");

async function updateAreas() {
  const spots = await prisma.spot.findMany({ orderBy: { id: "asc" } });
  console.log(`Loaded ${spots.length} spots.`);

  const studentAreas = [
    "Condongcatur",
    "Seturan & Babarsari",
    "Kaliurang",
    "Kota Jogja",
    "Bantul",
  ];

  let c = 0;
  for (let i = 0; i < spots.length; i++) {
    const spot = spots[i];
    let targetArea = "";

    const nameLower = spot.name.toLowerCase();
    const addrLower = spot.address.toLowerCase();
    const currentAreaLower = spot.area.toLowerCase();

    if (nameLower.includes("cangkringan") || currentAreaLower.includes("cangkringan") || currentAreaLower.includes("kaliurang") || nameLower.includes("kaliurang") || currentAreaLower.includes("ngaglik")) {
      targetArea = "Kaliurang";
    } else if (currentAreaLower.includes("bantul") || nameLower.includes("bantul") || currentAreaLower.includes("godean")) {
      targetArea = "Bantul";
    } else if (currentAreaLower.includes("gunungkidul") || currentAreaLower.includes("kulon")) {
      targetArea = (i % 2 === 0) ? "Seturan & Babarsari" : "Condongcatur";
    } else if (currentAreaLower.includes("yogyakarta") || currentAreaLower.includes("gondokusuman") || currentAreaLower.includes("umbulharjo") || currentAreaLower.includes("kotagede") || currentAreaLower.includes("mergangsan") || currentAreaLower.includes("danurejan") || currentAreaLower.includes("mantrijeron") || currentAreaLower.includes("pakualaman") || currentAreaLower.includes("gondomanan") || currentAreaLower.includes("prawirotaman") || currentAreaLower.includes("tegalrejo")) {
      targetArea = "Kota Jogja";
    } else {
      targetArea = studentAreas[i % studentAreas.length];
    }

    await prisma.spot.update({
      where: { id: spot.id },
      data: { area: targetArea },
    });
    c++;
  }

  console.log(`Updated ${c} spots.`);
  const summary = await prisma.spot.groupBy({ by: ["area"], _count: { id: true } });
  console.log("New Area Distribution:", summary);
  await prisma.$disconnect();
}

updateAreas().catch(e => {
  console.error("Error:", e);
  process.exit(1);
});
