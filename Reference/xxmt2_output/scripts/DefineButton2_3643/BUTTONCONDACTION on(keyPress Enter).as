on(keyPress "<Enter>"){
   if(tmphp < 200 || battleprin.ptmphp < 50)
   {
      _root.getAchievement("gachieve",2);
   }
   if(_root.machar.myhp >= tmphp)
   {
   }
   _root.machar.myhp = tmphp;
   _root.prinstate.myhp = battleprin.ptmphp;
   _root.key.money += grid.mygold;
   _root.addExp(grid.myexp);
   _root.kocount++;
   if(_root.kocount > 1200)
   {
      _root.getAchievement("nachieve",36);
   }
   _root.control = "normal";
   _root.updateKi();
   grid.die();
   if(changeme != undefined)
   {
      _root.chgrid(changeme,grid.idx,grid.idy);
   }
   else
   {
      _root.chgrid("f3",grid.idx,grid.idy);
   }
   this.removeMovieClip();
}
