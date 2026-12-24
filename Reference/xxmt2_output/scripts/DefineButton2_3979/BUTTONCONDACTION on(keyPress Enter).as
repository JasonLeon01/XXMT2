on(keyPress "<Enter>"){
   msg = _root.tmsg;
   msg.id[2] = "h12";
   msg.name[2] = "白银史莱姆";
   msg.msg = new Array();
   msg.msg.push("2在战斗中，它会不断射出三种不同的魔法弹，而你只能用相同的魔法弹抵消它们。如果你能抵消的是紫色秘法魔法弹，它便会受秘法影响而延迟攻击！");
   msg.msg.push("2你可以善用这空档去攻击它，但另一边它会随机启动冰力墙或炎力墙，你必须用相反属性的魔法弹才可使它受伤。");
   _root.showDialog();
   this.removeMovieClip();
}
