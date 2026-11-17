const express = require('express');
const router = express.Router();
const spotController = require('../controllers/spotController');

router.get('/', spotController.getSpots);
router.get('/:id', spotController.getSpotById);
router.post('/', spotController.createSpot);
router.patch('/:id/crowd', spotController.updateCrowd);
router.post('/:id/reviews', spotController.addReview);

module.exports = router;
