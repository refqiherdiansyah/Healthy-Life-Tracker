const router = require('express').Router();
const c = require('../controllers/combinedControllers');
const { authMiddleware } = require('../middleware/auth');

router.use(authMiddleware);
router.get('/',          c.getNotifications);
router.post('/',         c.createNotification);
router.patch('/:id/read', c.markRead);
router.patch('/read-all', c.markAllRead);
router.delete('/:id',    c.deleteNotification);

module.exports = router;
