const router = require('express').Router();
const c = require('../controllers/combinedControllers');
const { authMiddleware } = require('../middleware/auth');

router.use(authMiddleware);
router.get('/',   c.getProfile);
router.patch('/', c.updateProfile);

module.exports = router;
