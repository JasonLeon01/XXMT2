on(keyPress "<Enter>"){
   _root.diereason = "已放弃游戏";
   _root.recordGame(0);
   _root.gotoAndPlay("submit_ranking");
   this.removeMovieClip();
}
