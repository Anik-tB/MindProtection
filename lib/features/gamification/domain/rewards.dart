/// Points and levels. Level n needs n times 100 points to reach the next one.
({int level, int xp, int coins}) addReward({
  required int level,
  required int xp,
  required int coins,
  int addXp = 0,
  int addCoins = 0,
}) {
  var newLevel = level < 1 ? 1 : level;
  var newXp = xp + addXp;
  var newCoins = coins + addCoins;
  while (newXp >= newLevel * 100) {
    newXp -= newLevel * 100;
    newLevel++;
    newCoins += newLevel * 20;
  }
  return (level: newLevel, xp: newXp, coins: newCoins);
}
