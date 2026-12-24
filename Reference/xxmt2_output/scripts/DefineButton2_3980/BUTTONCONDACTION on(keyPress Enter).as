on(keyPress "<Enter>"){
   msg = _root.tmsg;
   msg.id[2] = "h12";
   msg.name[2] = "白银史莱姆";
   msg.msg = new Array();
   msg.msg.push("2在战斗中你能看到右边有一些宝石合成的方法，当画面中有某一种宝石掉下来时，你只需合成这种宝石就能把它打碎从而对它做成伤害。");
   msg.msg.push("2如果你未能及时打碎宝石或合成一颗画面内没有的宝石时，你便会受伤了！");
   _root.showDialog();
   this.removeMovieClip();
}
