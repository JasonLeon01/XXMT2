damage = Math.round(damage * ratio);
_root.showDmg(damage,_root.battle.mypic._x - 16,_root.battle.mypic._y + 20);
takeDamage(damage,"me");
