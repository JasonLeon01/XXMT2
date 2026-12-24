on(keyPress "<Enter>"){
   msg = _root.tmsg;
   msg.id[2] = "h12";
   msg.name[2] = "白银史莱姆";
   msg.msg = new Array();
   msg.msg.push("2白银之穴是我们白银系怪物的乐园，一般来说其它东西是不会进来的！");
   msg.msg.push("2因为我们闷得太过，间中是会接受像你这样有斗志的人进内挑战的。");
   msg.msg.push("2但直至目前为止，是没有人能平安回来的，嘻嘻...");
   _root.showDialog();
   this.removeMovieClip();
}
