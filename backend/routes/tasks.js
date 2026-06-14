const router = require('express').Router();
const c = require('../controllers/combinedControllers');
const { authMiddleware } = require('../middleware/auth');

router.use(authMiddleware);
router.get('/',  c.getTasks);
router.post('/', c.createTask);

module.exports = router;
