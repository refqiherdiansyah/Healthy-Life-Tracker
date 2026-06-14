const router = require('express').Router();
const c = require('../controllers/combinedControllers');
const { authMiddleware, adminMiddleware } = require('../middleware/auth');

router.use(authMiddleware);
router.get('/me',  c.exportUserCSV);
router.get('/all', adminMiddleware, c.exportAllCSV);

module.exports = router;
