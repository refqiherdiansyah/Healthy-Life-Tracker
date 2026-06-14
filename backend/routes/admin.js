const router = require('express').Router();
const c = require('../controllers/combinedControllers');
const { authMiddleware, adminMiddleware } = require('../middleware/auth');

router.use(authMiddleware, adminMiddleware);
router.get('/users', c.getAdminUsers);

module.exports = router;
