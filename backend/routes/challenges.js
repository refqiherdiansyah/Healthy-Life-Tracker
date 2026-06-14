const router = require('express').Router();
const c = require('../controllers/challengeController');
const { authMiddleware } = require('../middleware/auth');

router.use(authMiddleware);
router.get('/',                    c.getChallenges);
router.post('/:id/join',           c.joinChallenge);
router.patch('/:id/progress',      c.updateProgress);
router.get('/:id/leaderboard',     c.getLeaderboard);

module.exports = router;
