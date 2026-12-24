on(keyPress "<Enter>"){
   msg = _root.tmsg;
   msg.id[2] = "h12";
   msg.name[2] = "白银史莱姆";
   msg.msg = new Array();
   msg.msg.push("2在战斗中会不断有不同颜色的爆弹被制造出来，只要用同颜色的波动把爆弹消灭便能做成伤害了。");
   msg.msg.push("2而每个爆弹上都有一个数字代表它要表某颜色的波弹冲击这个次数才会被消灭！当然赶不及消灭的爆弹会令你受伤！");
   _root.showDialog();
   this.removeMovieClip();
}
