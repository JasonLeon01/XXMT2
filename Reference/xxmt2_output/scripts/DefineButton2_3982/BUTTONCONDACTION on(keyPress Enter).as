on(keyPress "<Enter>"){
   msg = _root.tmsg;
   msg.id[2] = "h12";
   msg.name[2] = "白银史莱姆";
   msg.msg = new Array();
   msg.msg.push("2在战斗中会不断有东西在画面上方冲着你而来，如果你撞上了大石便会对它做成伤害，如果你撞上了火墙你便会受伤。");
   msg.msg.push("2而火墙是可以使用你的冰盾技能去回避它！除了大石与火墙，还会有各式各样的药水能回复你的体力，尽量把握机会拿到更多药水来回复体力吧！");
   _root.showDialog();
   this.removeMovieClip();
}
