on(keyPress "<Enter>"){
   msg = _root.tmsg;
   msg.id[2] = "h12";
   msg.name[2] = "白银史莱姆";
   msg.msg = new Array();
   msg.msg.push("2里面？里面一共十五层，十五层都是除了我们的兄弟就什么都没有了！哈哈！");
   msg.msg.push("2你只会一层又一层遇到更多白银系怪物，只有将全部打败才可回来啊。");
   msg.msg.push("2如果你中途战死了也就与平常战死的后果一样了啊！");
   msg.msg.push("2顺带一提，在里面你是不能储存或读取进度的，建议你先储档才进去呢！");
   _root.showDialog();
   this.removeMovieClip();
}
