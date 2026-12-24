on(keyPress "<Enter>"){
   msg = _root.tmsg;
   msg.id[2] = "h12";
   msg.name[2] = "白银史莱姆";
   msg.msg = new Array();
   msg.msg.push("2哈哈，这洞穴只是为了满足你的战斗欲望而已。不进去不会有问题，而你能成功回来的话也是不会影响你现时的状态！");
   msg.msg.push("2就是说当你能成功回来时，我会替你回复至你进入时的体力，所以你不用担心失血过多影响你挑战最后的首领！");
   msg.msg.push("2不过我敢说，进去走一趟回来，你的游戏分数一定能够大大提升！哈哈！");
   msg.msg.push("2怎样？有一点点心动了吗？不过你只能进去一次啊！当你回来后我就不会再让你进入了，嘻嘻");
   _root.showDialog();
   this.removeMovieClip();
}
