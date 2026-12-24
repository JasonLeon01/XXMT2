on(keyPress "q"){
   if(canescape == undefined && tmphp > 0)
   {
      if(_root.machar.myhp > tmphp)
      {
         _root.machar.myhp = tmphp;
      }
      if(_root.prinstate.myhp > battleprin.ptmphp)
      {
         _root.prinstate.myhp = battleprin.ptmphp;
      }
      _root.control = "normal";
      this.removeMovieClip();
   }
}
