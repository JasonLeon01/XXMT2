on(keyPress "<Enter>"){
   msg = _root.tmsg;
   msg.id[2] = "h12";
   msg.name[2] = "白银史莱姆";
   msg.msg = new Array();
   msg.msg.push("2果然是快人快语，现在就跳下去吧！祝你路上好走，嘻嘻");
   msg.msg.push("8exittower-0");
   _root.showDialog();
   this.removeMovieClip();
}
