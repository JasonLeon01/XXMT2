on(keyPress "<Enter>"){
   msg = _root.tmsg;
   msg.id[2] = "h2";
   msg.name[2] = "识别老人";
   msg.id[3] = "i23";
   msg.name[3] = "风之翼";
   msg.msg = new Array();
   msg.msg.push("2好！那我说明一次如何使用风之翼吧！\n你先将精神集中在风之翼的宝石上，为它储满能量。");
   msg.msg.push("2然后握着它的羽毛便能飞翔了！");
   msg.msg.push("0好！我明白了！我试试看...");
   msg.msg.push("3(在发出光芒...)");
   msg.msg.push("2好！可以了！就是现在往下跳吧！！");
   msg.msg.push("0谢谢你！我一定会想办法回来救这里的人！");
   msg.msg.push("2我们等你带着好消息的回来！！！");
   msg.msg.push("8exittower-0");
   _root.showDialog();
   this.removeMovieClip();
}
