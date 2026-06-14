const router = require('express').Router();
const c = require('../controllers/habitController');
const { authMiddleware } = require('../middleware/auth');

router.use(authMiddleware);
router.get('/',               c.getHabits);
router.post('/',              c.createHabit);
router.patch('/:id',          c.updateHabit);
router.delete('/:id',         c.deleteHabit);
router.post('/:id/complete',  c.completeHabit);

module.exports = router;
