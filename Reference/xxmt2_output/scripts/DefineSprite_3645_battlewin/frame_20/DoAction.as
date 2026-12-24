stopAllSounds();
_root.control = "died";
_root.machar.myhp = tmphp;
_root.prinstate.myhp = battleprin.ptmphp;
_root.diereason = "与 " + mname + " 战斗中战败";
var tmp = _root.attachMovie("wgameover","over",_root.getNextHighestDepth());
tmp._x = 210;
tmp._y = 170;
stop();
