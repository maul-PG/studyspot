const express = require("express");
const spot = require("../controllers/spot.controller");

const router = express.Router();

router.get("/", spot.getAllSpots);
router.get("/:id", spot.getSpotById);
router.post("/", spot.createSpot);
router.post("/upload", spot.uploadSpotPhotos);
router.patch("/:id/crowd", spot.updateCrowdStatus);
router.post("/:id/reviews", spot.addReview);

module.exports = router;
