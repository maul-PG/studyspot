const fs = require("fs");
const path = require("path");

const UPLOAD_DIR = path.join(__dirname, "../../public/uploads");

const ensureUploadDir = () => {
  if (!fs.existsSync(UPLOAD_DIR)) {
    fs.mkdirSync(UPLOAD_DIR, { recursive: true });
  }
};

const saveBase64Images = async (images = []) => {
  ensureUploadDir();
  const urls = [];
  const timestamp = Date.now();

  for (let i = 0; i < Math.min(images.length, 5); i++) {
    const raw = images[i];
    if (!raw || typeof raw !== "string") continue;

    const base64Data = raw.replace(/^data:image\/\w+;base64,/, "");
    const buffer = Buffer.from(base64Data, "base64");
    const filename = `spot_${timestamp}_${i + 1}.webp`;
    const targetPath = path.join(UPLOAD_DIR, filename);

    fs.writeFileSync(targetPath, buffer);
    urls.push(`/public/uploads/${filename}`);
  }

  return urls;
};

module.exports = { saveBase64Images };
