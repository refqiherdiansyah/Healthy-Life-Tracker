const router = require('express').Router();
const c = require('../controllers/statsController');
const { authMiddleware, adminMiddleware } = require('../middleware/auth');

router.use(authMiddleware);
router.get('/summary',      c.getSummary);
router.get('/weekly',       c.getWeekly);
router.get('/daily',        c.getDaily);
router.get('/productivity', c.getProductivity);
router.get('/admin',        adminMiddleware, c.getAdminStats);

module.exports = router;
